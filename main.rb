require_relative 'r-lox/scanner'

def print_tokens(source)
  scanner = Scanner.new(source)
  tokens = scanner.scan
  tokens.each do |token|
    puts token.type
  end
end

def main
  if STDIN.tty?
    while (line = STDIN.gets)
      print_tokens(line)
    end
  else
    print_tokens(STDIN.read)
  end
end

main