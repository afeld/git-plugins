describe 'git-clean-local-branches' do
  def local_branches
    `git for-each-ref --format='%(refname:short)' refs/heads`.split
  end

  before do
    `git checkout --quiet -b main`
    `git commit --quiet --allow-empty -m "foo"`
    `git branch merged`
    `git checkout --quiet -b base`
    `git commit --quiet --allow-empty -m "base"`
    `git checkout --quiet -b current`
  end

  it "deletes branches merged into the primary one" do
    execute('git config init.defaultBranch main')
    execute('git clean-local-branches 2>&1')
    expect(local_branches).not_to include('merged')
  end

  it "keeps the primary branch, the current one, and those merged only into the current one" do
    execute('git config init.defaultBranch main')
    execute('git clean-local-branches 2>&1')
    expect(local_branches).to contain_exactly('base', 'current', 'main')
  end
end
