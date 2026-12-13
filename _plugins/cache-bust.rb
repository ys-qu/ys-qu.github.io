# based on https://distresssignal.org/busting-css-cache-with-jekyll-md5-hash
# https://gist.github.com/BryanSchuetz/2ee8c115096d7dd98f294362f6a667db
module Jekyll
  module CacheBust
    class CacheDigester
      require 'digest/md5'
      require 'pathname'

      attr_accessor :file_name, :directory

      def initialize(file_name:, directory: nil)
        self.file_name = file_name
        self.directory = directory
      end

      def digest!
        [file_name, '?', Digest::MD5.hexdigest(file_contents)].join
      end

      private

      # `directory` may be one path or a list; each entry is a directory
      # (hashed recursively) or a single file. Sorted so the hash is stable.
      def directory_files_content
        Array(directory)
          .flat_map { |path| File.directory?(path) ? Dir[File.join(path, '**', '*')] : [path] }
          .select { |f| File.file?(f) }
          .sort
          .map { |f| File.binread(f) }
          .join
      end

      def file_content
        local_file_name = file_name.slice((file_name.index('assets/')..-1))
        File.read(local_file_name)
      end

      def file_contents
        is_directory? ? file_content : directory_files_content
      end

      def is_directory?
        directory.nil?
      end
    end

    def bust_file_cache(file_name)
      CacheDigester.new(file_name: file_name, directory: nil).digest!
    end

    def bust_css_cache(file_name)
      # main.css is compiled from assets/css/main.scss plus the partials in _sass/,
      # so hash both; the old 'assets/_sass' path does not exist and always gave md5("").
      CacheDigester.new(file_name: file_name, directory: ['_sass', 'assets/css/main.scss']).digest!
    end
  end
end

Liquid::Template.register_filter(Jekyll::CacheBust)