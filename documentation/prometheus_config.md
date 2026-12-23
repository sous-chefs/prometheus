# prometheus_config

Writes the Prometheus configuration file.

## Actions

* `:create`
* `:delete`

## Properties

Common properties include `config_file`, `template_cookbook`, `template_source`, `rule_filenames`, `global_config`, `allow_external_config`, `user`, and `group`.

`prometheus_job` resources update the same template resource through the accumulator pattern.

The default template preserves structured global settings such as
`global_config 'external_labels' => { 'region' => 'west' }`.
Job names, label strings and rule filenames retain YAML punctuation.
