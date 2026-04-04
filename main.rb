# frozen_string_literal: true

require_relative 'r-lox/scanner'

def print_tokens(source)
  scanner = Scanner.new(source)
  tokens = scanner.scan
  tokens.each do |token|
    puts token.type
  end
end

def main
  if $stdin.tty?
    while (line = $stdin.gets)
      print_tokens(line)
    end
  else
    print_tokens($stdin.read)
  end
end

main
