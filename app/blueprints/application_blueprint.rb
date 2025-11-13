# frozen_string_literal: true

# Base blueprint that wraps all responses in a 'data' key
class ApplicationBlueprint < Blueprinter::Base
  def self.render_as_hash(object, options = {})
    super(object, options.merge(root: :data))
  end
end
