# frozen_string_literal: true

namespace :minted_druids do
  desc 'Import druids minted by suri from a CSV; re-running should add 0'
  task :import_suri, [:path] => :environment do |_task, args|
    added = SuriDruidImporter.import(args.fetch(:path))
    puts "Added #{added} druids. #{MintedDruid.count} druids are now recorded as minted."
  end
end
