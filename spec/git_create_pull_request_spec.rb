describe 'git-create-pull-request' do
  def remote_head(branch)
    execute("git ls-remote origin refs/heads/#{branch}").split.first
  end

  let(:remote) { File.join(WORKING_DIR, '.git', 'remote.git') }
  let(:stubs) { File.join(WORKING_DIR, '.git', 'stubs') }

  def stub(name, script)
    FileUtils.mkdir_p(stubs)
    File.write(File.join(stubs, name), "#!/bin/sh\n#{script}\n", perm: 0755)
  end

  def create_pull_request
    bin = File.expand_path('../../bin', __FILE__)
    env = "GIT_SSH_COMMAND=#{stubs}/ssh GIT_SSH_VARIANT=simple PATH=#{stubs}:#{bin}:$PATH"
    `#{env} #{bin}/git-create-pull-request 2>&1`
  end

  before do
    # no browser
    stub('open', '')
    # serve pushes to GitHub from the local repository; the last argument is the command to run remotely
    stub('ssh', %(for command; do :; done\nexec ${command%% *} "#{remote}"))

    `git init --quiet --bare #{remote}`
    `git checkout --quiet -b main`
    `git commit --quiet --allow-empty -m "foo"`
    `git remote add origin #{remote}`
    `git push --quiet -u origin main 2>&1`
    `git remote set-head origin main`
    `git config remote.origin.pushurl git@github.com:afeld/git-plugins-test.git`
    # push.default=upstream is what would send a branch tracking main to main
    `git config push.default upstream`
  end

  it "pushes to a branch of the same name, even when tracking the primary one" do
    main = remote_head('main')
    `git checkout --quiet -b feature --track origin/main 2>&1`
    `git commit --quiet --allow-empty -m "feature work"`
    create_pull_request
    expect(remote_head('main')).to eq(main)
    expect(remote_head('feature')).to eq(execute('git rev-parse HEAD').strip)
  end

  it "refuses to push a detached HEAD" do
    `git checkout --quiet --detach`
    create_pull_request
    expect($?).not_to be_success
  end

  it "refuses to push the primary branch" do
    main = remote_head('main')
    `git commit --quiet --allow-empty -m "straight to main"`
    create_pull_request
    expect($?).not_to be_success
    expect(remote_head('main')).to eq(main)
  end
end
