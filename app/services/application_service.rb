# frozen_string_literal: true

# Base class for all service objects
class ApplicationService
  def self.call(...) = new(...).call
end
