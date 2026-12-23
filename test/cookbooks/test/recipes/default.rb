prometheus_install 'prometheus'

prometheus_config 'prometheus'

prometheus_job 'prometheus' do
  scrape_interval '15s'
  target 'localhost:9090'
  scheme 'http'
  honor_timestamps false
  sample_limit 0
  labels 'cluster' => 'west: #1'
  relabel_configs [{ 'target_label' => 'team', 'replacement' => 'ops' }]
end

prometheus_service 'prometheus'
