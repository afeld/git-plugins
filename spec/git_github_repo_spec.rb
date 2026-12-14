describe 'git-github-repo' do
  def repo_for(url)
    `git remote add origin #{url}`
    execute('git github-repo 2>/dev/null')
  end

  {
    "SCP-style" => 'git@github.com:afeld/git-plugins-test.git',
    "https:// with .git" => 'https://github.com/afeld/git-plugins-test.git',
    "https:// without .git" => 'https://github.com/afeld/git-plugins-test',
    "https:// with a username" => 'https://someone@github.com/afeld/git-plugins-test.git',
    "ssh://" => 'ssh://git@github.com/afeld/git-plugins-test.git',
  }.each do |description, url|
    it "handles #{description} remotes" do
      expect(repo_for(url)).to eq("afeld/git-plugins-test\n")
    end
  end

  it "fails for paths" do
    expect(repo_for('../somewhere.git')).to eq("")
    expect($?).not_to be_success
  end

  it "fails for non-GitHub remotes" do
    expect(repo_for('git@gitlab.com:afeld/git-plugins-test.git')).to eq("")
    expect($?).not_to be_success
  end
end
