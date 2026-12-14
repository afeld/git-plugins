describe 'git-clean-local-branches' do
  def local_branches
    `git for-each-ref --format='%(refname:short)' refs/heads`.split
  end

  before do
    `git checkout --quiet -b main`
    commit_file('foo')
    `git branch merged`
    `git checkout --quiet -b base`
    commit_file('base')
    `git checkout --quiet -b current`
  end

  it "deletes branches merged into the primary one" do
    execute('git config init.defaultBranch main')
    execute('git clean-local-branches 2>&1')
    expect(local_branches).not_to include('merged')
  end

  it "deletes squash-merged branches" do
    execute('git config init.defaultBranch main')
    `git checkout --quiet -b squashed main`
    commit_file('one')
    commit_file('two')
    `git checkout --quiet main`
    `git merge --quiet --squash squashed`
    `git commit --quiet -m "squashed"`
    commit_file('later')
    `git checkout --quiet current`
    execute('git clean-local-branches 2>&1')
    expect(local_branches).not_to include('squashed')
  end

  it "keeps the primary branch, the current one, and those merged only into the current one" do
    execute('git config init.defaultBranch main')
    execute('git clean-local-branches 2>&1')
    expect(local_branches).to contain_exactly('base', 'current', 'main')
  end

  it "skips branches checked out in other worktrees" do
    execute('git config init.defaultBranch main')
    `git worktree add --quiet .git/elsewhere merged 2>&1`
    output = execute('git clean-local-branches 2>&1')
    expect(output).not_to include('error')
    expect(local_branches).to include('merged')
  end

  it "keeps unreachable objects, so that dropped stashes can be recovered" do
    execute('git config init.defaultBranch main')
    `echo "some work" > file.txt`
    `git add file.txt`
    `git stash --quiet`
    stash = `git rev-parse stash`.strip
    `git stash drop --quiet`
    execute('git clean-local-branches 2>&1')
    expect(execute("git cat-file -t #{stash}")).to eq("commit\n")
  end
end
