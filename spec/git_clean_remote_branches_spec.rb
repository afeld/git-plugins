describe 'git-clean-remote-branches' do
  def remote_branches
    execute('git ls-remote --heads origin').scan(%r{refs/heads/(\S+)}).flatten
  end

  before do
    # inside .git, so that it's removed along with the working directory
    remote = File.join(WORKING_DIR, '.git', 'remote.git')
    `git init --quiet --bare #{remote}`
    `git checkout --quiet -b main`
    commit_file('foo')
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
    Dir.chdir(other) { commit_file('theirs') }
    `git -C #{other} push --quiet origin merged 2>&1`
    execute('git clean-remote-branches 2>&1')
    expect(remote_branches).to include('merged')
  end

  it "deletes squash-merged branches" do
    `git checkout --quiet -b squashed main`
    commit_file('one')
    commit_file('two')
    `git push --quiet origin squashed 2>&1`
    `git checkout --quiet main`
    `git merge --quiet --squash squashed`
    `git commit --quiet -m "squashed"`
    commit_file('later')
    `git push --quiet origin main 2>&1`
    `git checkout --quiet current`
    execute('git clean-remote-branches 2>&1')
    expect(remote_branches).not_to include('squashed')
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

  it "keeps long-lived branches, even when merged" do
    long_lived = %w[dev develop development gh-pages master prod production release/1.0 stage staging]
    long_lived.each { |branch| `git push --quiet origin main:#{branch} 2>&1` }
    execute('git clean-remote-branches 2>&1')
    expect(remote_branches).to include(*long_lived)
  end

  it "deletes merged branches that only resemble long-lived ones" do
    lookalikes = %w[develop-fix fix/production releases]
    lookalikes.each { |branch| `git push --quiet origin main:#{branch} 2>&1` }
    execute('git clean-remote-branches 2>&1')
    expect(remote_branches).not_to include(*lookalikes)
  end

  it "keeps the current branch's upstream when its name differs" do
    `git push --quiet -u origin current:elsewhere 2>&1`
    execute('git clean-remote-branches 2>&1')
    expect(remote_branches).to include('elsewhere')
  end

  it "keeps a branch merged into the current one but not the primary one" do
    commit_file('base')
    `git push --quiet origin current:base 2>&1`
    `git checkout --quiet -b stacked`
    execute('git clean-remote-branches 2>&1')
    expect(remote_branches).to include('base')
  end

  it "compares against the primary branch of the upstream remote" do
    upstream = File.join(WORKING_DIR, '.git', 'upstream.git')
    `git init --quiet --bare #{upstream}`
    `git remote add upstream #{upstream}`
    commit_file('merged-upstream')
    `git push --quiet origin current:merged-upstream 2>&1`
    `git push --quiet upstream current:main 2>&1`
    `git fetch --quiet upstream 2>&1`
    `git remote set-head upstream main`
    execute('git clean-remote-branches 2>&1')
    expect(remote_branches).not_to include('merged-upstream')
  end
end
