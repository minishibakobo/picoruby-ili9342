load File.join(MRUBY_ROOT, "build_config", "default.rb")
MRuby.targets["host"].instance_eval do
  gem gemdir: File.expand_path("..", __dir__)
end
