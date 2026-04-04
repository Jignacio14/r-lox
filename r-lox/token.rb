# frozen_string_literal: true

# Represents a single lexical token produced by the Scanner.
class Token
  attr_reader :type

  def initialize(type)
    @type = type
  end
end
