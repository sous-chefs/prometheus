# prometheus_job

Adds a scrape job to a `prometheus_config` template resource.

## Actions

* `:create`
* `:delete`

## Properties

* `scrape_interval`
* `scrape_timeout`
* `labels`
* `target`
* `metrics_path`
* `config_file`
* `allow_external_config`

## Scrape policy

Declare `prometheus_config` before its jobs. A job needs a target only on
creation. Deleting a job removes its entry from the accumulated jobs for this
run and leaves the shared file in place. Use `prometheus_config` to delete
the entire file. Externally managed jobs leave sibling jobs alone.

```ruby
prometheus_job 'web' do
  target ['web1.example.org:443', 'web2.example.org:443']
  scheme 'https'
  scrape_params 'module' => ['http']
  honor_labels true
  honor_timestamps false
  follow_redirects false
  enable_compression true
  sample_limit 5000
  target_limit 10
  relabel_configs [{ 'target_label' => 'team', 'replacement' => 'ops' }]
  metric_relabel_configs [{ 'source_labels' => ['__name__'], 'regex' => 'debug_.*', 'action' => 'drop' }]
end
```

All policy settings are optional. Use `http` or `https` for the scheme.
Map query parameters to arrays of strings. A zero sample or target limit
disables that limit. Both relabelling lists preserve order. Target rules
apply before scraping and metric rules apply before ingestion.
