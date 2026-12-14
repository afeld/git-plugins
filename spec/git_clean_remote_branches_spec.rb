describe 'git-clean-remote-branches' do
  def remote_branches
    execute('git ls-remote --heads origin').scan(%r{refs/heads/(\S+)}).flatten
  end

  before do
    # inside .git, so that it's removed along with the working directory
    remote = File.join(WORKING_DIR, '.git', 'remote.git')
    `git init --quiet --bare #{remote}`
    `git checkout --quiet -b main`
    `git commit --quiet --allow-empty -m "foo"`
    `git remote add origin #{remote}`
    `git push --quiet -u origin main 2>&1`
    `git remote set-head origin main`
    `git push --quiet origin main:merged 2>&1`
    `git checkout --quiet -b current`
    `git push --quiet -u origin current 2>&1`
  end

  it "deletes merged branches" do
    execute('git clean-remote-branches 2>&1')
    expect(remote_branches).not_to include('merged')
  end

  it "keeps the primary and current branches" do
    execute('git clean-remote-branches 2>&1')
    expect(remote_branches).to include('main', 'current')
  end

  it "keeps the current branch's upstream when its name differs" do
    `git push --quiet -u origin current:elsewhere 2>&1`
    execute('git clean-remote-branches 2>&1')
    expect(remote_branches).to include('elsewhere')
  end
end
