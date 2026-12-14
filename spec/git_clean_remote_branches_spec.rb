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

  it "keeps a branch that got new commits since the last fetch" do
    other = File.join(WORKING_DIR, '.git', 'other')
    `git clone --quiet --branch merged #{File.join(WORKING_DIR, '.git', 'remote.git')} #{other} 2>&1`
    `git -C #{other} commit --quiet --allow-empty -m "someone else's work"`
    `git -C #{other} push --quiet origin merged 2>&1`
    execute('git clean-remote-branches 2>&1')
    expect(remote_branches).to include('merged')
  end

  it "deletes merged branches" do
    execute('git clean-remote-branches 2>&1')
    expect(remote_branches).not_to include('merged')
  end

  it "deletes merged branches with a detached HEAD" do
    `git checkout --quiet --detach`
    execute('git clean-remote-branches 2>&1')
    expect(remote_branches).to eq(['main'])
  end

  it "deletes merged branches whose names contain HEAD or origin/" do
    `git push --quiet origin main:update-HEAD 2>&1`
    `git push --quiet origin main:fix/origin/thing 2>&1`
    execute('git clean-remote-branches 2>&1')
    expect(remote_branches).not_to include('update-HEAD', 'fix/origin/thing')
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

  it "keeps a branch merged into the current one but not the primary one" do
    `git commit --quiet --allow-empty -m "base"`
    `git push --quiet origin current:base 2>&1`
    `git checkout --quiet -b stacked`
    execute('git clean-remote-branches 2>&1')
    expect(remote_branches).to include('base')
  end

  it "compares against the primary branch of the upstream remote" do
    upstream = File.join(WORKING_DIR, '.git', 'upstream.git')
    `git init --quiet --bare #{upstream}`
    `git remote add upstream #{upstream}`
    `git commit --quiet --allow-empty -m "merged upstream"`
    `git push --quiet origin current:merged-upstream 2>&1`
    `git push --quiet upstream current:main 2>&1`
    `git fetch --quiet upstream 2>&1`
    `git remote set-head upstream main`
    execute('git clean-remote-branches 2>&1')
    expect(remote_branches).not_to include('merged-upstream')
  end
end
