# frozen_string_literal: true

provides :prometheus_job
unified_mode true

property :scrape_interval, String
property :scrape_timeout, String
property :labels, Hash
property :scheme, String, equal_to: %w(http https)
property :scrape_params, Hash, callbacks: {
  'must map parameter names to lists of strings' => proc { |map| map.values.all? { |v| v.is_a?(Array) && v.all?(String) } },
}
property :honor_labels, [true, false]
property :honor_timestamps, [true, false]
property :follow_redirects, [true, false]
property :enable_compression, [true, false]
property :sample_limit, Integer, callbacks: { 'must be nonnegative' => proc { |v| v >= 0 } }
property :target_limit, Integer, callbacks: { 'must be nonnegative' => proc { |v| v >= 0 } }
property :relabel_configs, Array, callbacks: { 'must contain rule hashes' => proc { |rules| rules.all?(Hash) } }
property :metric_relabel_configs, Array, callbacks: { 'must contain rule hashes' => proc { |rules| rules.all?(Hash) } }
property :target, [Array, String], required: [:create]
property :metrics_path, String, default: '/metrics'
property :config_file, String, default: '/opt/prometheus/prometheus.yml'
property :allow_external_config, [true, false], default: false

default_action :create

action :create do
  next if new_resource.allow_external_config

  job_resource = new_resource
  settings = %i(scrape_interval scrape_timeout target metrics_path labels scheme honor_labels
                honor_timestamps follow_redirects enable_compression sample_limit target_limit
                relabel_configs metric_relabel_configs).to_h { |key| [key.to_s, job_resource.public_send(key)] }.compact
  settings['params'] = job_resource.scrape_params if job_resource.scrape_params

  with_run_context :root do
    edit_resource(:template, job_resource.config_file) do
      variables[:jobs] ||= {}
      variables[:jobs][job_resource.name] = settings
      action :nothing
      delayed_action :create
    end
  end
end

action :delete do
  next if new_resource.allow_external_config

  with_run_context :root do
    config = find_resource(:template, new_resource.config_file)
    config.variables[:jobs]&.delete(new_resource.name) if config
  end
end
