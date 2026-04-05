# frozen_string_literal: true

require_relative 'token'
require_relative 'token_type'
require_relative 'characters'

# Lexical scanner for the Lox language. Converts source text into a flat list of tokens.
class Scanner
  def initialize(source)
    @start = 0
    @current = 0
    @source = source
    @line = 1
  end

  def scan
    tokens = []
    until at_end?
      @start = @current
      token = scan_token
      tokens << token unless token.nil?
    end

    tokens << Token.new(TokenType::EOF)
  end

  def number
    scanned_dots = 0

    while peek.match?(Characters::NUMBER) || peek == '.'
      scanned_dots += 1 if peek == '.'
      advance
    end

    raise "Invalid number at line #{@line}" if scanned_dots > 1

    raise "Number terminated with dot at line #{@line}" if @source[@current - 1] == '.'

    @source[@start...@current].to_f

    Token.new(TokenType::NUMBER)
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
    when Characters::SEMICOLON
      Token.new(TokenType::SEMICOLON)
    when Characters::QUESTION
      Token.new(TokenType::QUESTION)
    when Characters::COLON
      Token.new(TokenType::COLON)
    when Characters::PERCENT
      Token.new(TokenType::PERCENT)
    when Characters::STAR
      Token.new(TokenType::STAR)
    when Characters::SLASH
      handle_slash
    when Characters::NUMBER
      number

    when Characters::PLUS
      double_tokens(Characters::PLUS, TokenType::PLUS, TokenType::PLUS_PLUS)
    when Characters::EQUAL
      if match?(Characters::EQUAL)
        Token.new(TokenType::EQUAL_EQUAL)
      else
        Token.new(TokenType::EQUAL)
      end
    when Characters::BANG
      handle_concat_tokens(Characters::EQUAL, TokenType::BANG, TokenType::BANG_EQUAL)
    when Characters::GREATER
      handle_concat_tokens(Characters::EQUAL, TokenType::GREATER, TokenType::GREATER_EQUAL)
    when Characters::LESS
      handle_concat_tokens(Characters::EQUAL, TokenType::LESS, TokenType::LESS_EQUAL)
    else
      raise "Unexpected character: #{char} at line #{@line}"
    end
  end

  def handle_slash
    if match?(Characters::SLASH)
      while peek != Characters::NEWLINE && !at_end?
        advance
      end
      nil
    elsif match?(Characters::STAR)
      level = 1
      until level.zero? || at_end?
        if peek == Characters::NEWLINE
          @line += 1
          advance
          next
        elsif peek == Characters::STAR && peek_next == Characters::SLASH
          advance
          advance
          level -= 1
          next
        elsif peek == Characters::SLASH && peek_next == Characters::STAR
          advance
          advance
          level += 1
          next
        end
        advance
      end
      if level.positive?
        raise "Unterminated block comment at line #{@line}"
      end
      nil
    else
      Token.new(TokenType::SLASH)
    end
  end


  def double_tokens(char, single_type, double_type)
    if match?(char)
      Token.new(double_type)
    else
      Token.new(single_type)
    end
  end

  def handle_concat_tokens(char, single_type, double_type)
    if match?(char)
      Token.new(double_type)
    else
      Token.new(single_type)
    end
  end

  def match?(expected)
    return false if at_end?
    return false if @source[@current] != expected

    @current += 1
    true
  end

  def advance
    char = @source[@current]
    @current += 1
    char
  end

  def peek
    return "\0" if at_end?

    @source[@current]
  end

  def peek_next
    return "\0" if @current + 1 >= @source.length

    @source[@current + 1]
  end

  def at_end?
    @current >= @source.length
  end
end
