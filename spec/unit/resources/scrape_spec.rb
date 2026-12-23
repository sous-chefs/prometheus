# frozen_string_literal: true

require 'spec_helper'
require 'yaml'

describe 'Prometheus scrape configuration' do
  step_into :prometheus_config, :prometheus_job
  platform 'ubuntu', '22.04'
  let(:path) { '/opt/prometheus/prometheus.yml' }

  context 'when a recipe removes a single job' do
    recipe do
      prometheus_config 'main'
      prometheus_job 'keep' do
        target 'localhost:9090'
      end
      prometheus_job 'remove' do
        target 'localhost:9091'
        action [:create, :delete]
      end
      prometheus_job 'external' do
        allow_external_config true
        target 'other:8080'
      end
    end

    it 'preserves the shared configuration and other jobs' do
      is_expected.not_to delete_file(path)
      expect(chef_run.template(path).variables[:jobs].keys).to eq(['keep'])
    end
  end

  context 'without a managed template' do
    recipe do
      prometheus_job 'retired' do
        action :delete
      end
    end
    it { is_expected.not_to delete_file(path) }
  end

  context 'with structured settings' do
    recipe do
      prometheus_config 'main' do
        global_config 'external_labels' => { 'cluster' => 'west: #1' }
        rule_filenames ['/srv/rules #1.yml']
      end
      prometheus_job 'app "blue"' do
        target ['app:443', 'app2:443']
        labels 'zone' => 'true', 'number' => '001'
        scheme 'https'
        scrape_params 'module' => %w(http tcp)
        honor_labels true
        honor_timestamps false
        follow_redirects false
        enable_compression false
        sample_limit 0
        target_limit 20
        relabel_configs [{ 'action' => 'keep', 'regex' => 'app.*', 'source_labels' => ['__address__'] }]
        metric_relabel_configs [{ 'action' => 'drop', 'regex' => 'debug.*', 'source_labels' => ['__name__'] }]
      end
    end

    it 'preserves YAML types, strings and stage-specific rules' do
      expect(chef_run).to render_file(path).with_content { |text|
        config = YAML.safe_load(text)
        expect(config.dig('global', 'external_labels', 'cluster')).to eq('west: #1')
        expect(config['rule_files']).to eq(['/srv/rules #1.yml'])
        job = config.fetch('scrape_configs').first
        expect(job).to include('job_name' => 'app "blue"', 'scheme' => 'https', 'params' => { 'module' => %w(http tcp) },
                               'honor_labels' => true, 'honor_timestamps' => false, 'follow_redirects' => false,
                               'enable_compression' => false, 'sample_limit' => 0, 'target_limit' => 20)
        expect(job.dig('static_configs', 0, 'labels')).to eq('zone' => 'true', 'number' => '001')
        expect(job.dig('relabel_configs', 0, 'action')).to eq('keep')
        expect(job.dig('metric_relabel_configs', 0, 'action')).to eq('drop')
      }
    end
  end
end
