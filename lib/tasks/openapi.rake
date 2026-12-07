# frozen_string_literal: true

namespace :openapi do
  desc 'Update the cocina-models tag in openapi.yml to match the version in Gemfile.lock'
  # Only reads Gemfile.lock and rewrites openapi.yml, so it doesn't need to load the app.
  task :sync_cocina_version do # rubocop:disable Rails/RakeEnvironment
    lockfile = Bundler::LockfileParser.new(Bundler.read_file(Bundler.default_lockfile))
    cocina_gem = lockfile.specs.find { |s| s.name == 'cocina-models' }
    version = cocina_gem.version.to_s
    path = Rails.root.join('openapi.yml')
    pattern = %r{(raw\.githubusercontent\.com/sul-dlss/cocina-models/refs/tags/v)[\d.]+/}
    original = File.read(path)
    raise "No cocina-models references found in #{path}" unless original.match?(pattern)

    updated = original.gsub(pattern, "\\1#{version}/")
    if updated == original
      puts "openapi.yml already references cocina-models v#{version}"
    else
      File.write(path, updated)
      puts "Updated openapi.yml to reference cocina-models v#{version}"
    end
  end
end
