require_relative 'token_type'

class Parser
  def initialize(tokens)
    @tokens = tokens
    @current = 0
  end

  def parse
    statements = []
    until at_end? statements.append(statement)
    end
    statements
  end

  def statement
    nil
  end

  def at_end?
    peak == TokenType::EOF
  end

  def match?(token_types)
    token_types.each do |token_type|
      if peek.token_type == token_type
        advance
        return true
      end
    end
    false
  end

  def advance
    token = peak
    @current += 1 unless at_end?
    token
  end

  def peak
    @tokens[@current]
  end
end
