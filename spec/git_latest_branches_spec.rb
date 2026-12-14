describe 'git-latest-branches' do
  it "lists the remote branches without the remote's HEAD" do
    remote = File.join(WORKING_DIR, '.git', 'remote.git')
    `git init --quiet --bare #{remote}`
    `git checkout --quiet -b main`
    commit_file('foo')
    `git remote add origin #{remote}`
    `git push --quiet origin main main:other 2>&1`
    `git remote set-head origin main`
    branches = execute('git latest-branches').lines.map { |line| line.split.last }
    expect(branches).to contain_exactly('origin/main', 'origin/other')
  end
end
