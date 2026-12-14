describe 'git-update' do
  before do
    `git checkout --quiet -b main`
    `git config init.defaultBranch main`
    commit_file('base')
    `git checkout --quiet -b feature`
    commit_file('feature')
    `git checkout --quiet main`
    commit_file('primary')
    `git checkout --quiet feature`
  end

  it "rebases the current branch onto the primary one" do
    execute('git update 2>&1')
    expect(execute('git log --format=%s')).to eq("feature\nprimary\nbase\n")
  end
end
