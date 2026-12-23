control 'prometheus' do
  impact 1.0
  title 'Prometheus is installed and managed by systemd'

  describe file('/opt/prometheus/prometheus.yml') do
    it { should exist }
    its('owner') { should eq 'prometheus' }
  end

  describe command('/opt/prometheus/promtool check config /opt/prometheus/prometheus.yml') do
    its('exit_status') { should eq 0 }
  end

  describe systemd_service('prometheus') do
    it { should be_running }
    it { should be_enabled }
    it { should be_installed }
  end
end
