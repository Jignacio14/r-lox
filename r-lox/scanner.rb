require_relative 'token'
require_relative 'tokenType'
require_relative 'characters'

class Scanner
  def initialize(source)
    @current = 0
    @source = source
    @line = 1
  end

  def scan
    tokens = []
    while !is_at_end?
      token = scan_token
      tokens << token unless token.nil?
    end

    tokens << Token.new(TokenType::EOF)
  end

  def scan_token
    char = advance
    case char
    when Characters::NEWLINE
      @line += 1
      nil
    when Characters::SPACE, Characters::CARRIAGE_RETURN, Characters::TAB
      nil
    when Characters::LEFT_PAREN
      Token.new(TokenType::LEFT_PAREN)
    when Characters::RIGHT_PAREN
      Token.new(TokenType::RIGHT_PAREN)
    when Characters::LEFT_BRACE
      Token.new(TokenType::LEFT_BRACE)
    when Characters::RIGHT_BRACE
      Token.new(TokenType::RIGHT_BRACE)
    when Characters::COMMA
      Token.new(TokenType::COMMA)
    when Characters::MINUS
      Token.new(TokenType::MINUS)
    when Characters::PLUS
      Token.new(TokenType::PLUS)
    when Characters::SEMICOLON
      Token.new(TokenType::SEMICOLON)
    when Characters::QUESTION
      Token.new(TokenType::QUESTION)
    when Characters::COLON
      Token.new(TokenType::COLON)
    when Characters::PERCENT
      Token.new(TokenType::PERCENT)
    else
      raise "Unexpected character: #{char} at line #{@line}"
    end
  end

  def advance
    char = @source[@current]
    @current += 1
    char
  end

  def peek
    return "\0" if is_at_end?
    @source[@current]
  end

  def is_at_end?
    @current >= @source.length  
  end
end
