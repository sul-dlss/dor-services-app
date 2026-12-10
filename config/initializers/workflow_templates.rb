# frozen_string_literal: true

# Workflow templates change only with a deploy, so load them all once, at boot.
# Keyed by workflow name (the file name without .json); see Workflow::TemplateLoader.
Rails.application.config.x.workflow_templates = Rails.root.glob('config/workflows/*.json').to_h do |path|
  [path.basename('.json').to_s, JSON.parse(path.read, freeze: true)]
end.freeze
