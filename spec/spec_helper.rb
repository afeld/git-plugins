require 'fileutils'

WORKING_DIR = File.expand_path('../../tmp/scratch', __FILE__)

# ignore the machine's Git config, so that settings like push.default can't change the results
ENV['GIT_CONFIG_GLOBAL'] = File::NULL
ENV['GIT_CONFIG_NOSYSTEM'] = '1'
ENV['GIT_AUTHOR_NAME'] = ENV['GIT_COMMITTER_NAME'] = 'Sally Tester'
ENV['GIT_AUTHOR_EMAIL'] = ENV['GIT_COMMITTER_EMAIL'] = 'tester@example.com'

RSpec.configure do |config|
  config.order = 'random'
  config.raise_errors_for_deprecations!

  config.before do
    FileUtils.rm_rf(WORKING_DIR)
    init_repo
  end
end

def init_repo
  FileUtils.mkdir_p(WORKING_DIR)
  Dir.chdir(WORKING_DIR)
  `git init --quiet`
end

def commit_file(name)
  File.write("#{name}.txt", "#{name}\n")
  `git add #{name}.txt`
  `git commit --quiet -m #{name}`
end

def execute(command)
  # ensure the scripts from this repository are used
  script_path = File.join(File.dirname(__FILE__), '..', 'bin')
  `PATH=#{script_path}:$PATH #{command}`
end
