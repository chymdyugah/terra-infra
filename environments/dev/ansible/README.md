```bash
pip install ansible
ansible --version
ansible-playbook playbooks/signoz.yaml 
```

## Run playbooks from GitHub Actions through SSM

The manually triggered `Ansible` workflow runs on a GitHub-hosted runner and
connects to EC2 instances through AWS Systems Manager instead of SSH. Apply the
dev Terraform stack once to create the encrypted
`chymdy-ansible-ssm-851725227454-dev` transfer bucket before using the
workflow.

Choose `dev`, enter a playbook filename from `playbooks/`, and leave check mode
enabled for the first run. Extra variables must be a non-secret JSON object,
for example:

```json
{"signoz_update_apply": false}
```

Targets must be running, registered with Systems Manager, and tagged with one
of the names in `inventory/ssm.aws_ec2.yaml`. The instance profile already
includes `AmazonSSMManagedInstanceCore`. The workflow assumes the shared
`GithubActionsOIDCRole`, whose trust policy accepts workflows from any
repository in the `Chymdy-One` or `Hyper-Rail` GitHub organizations. Do not
put credentials in the `extra_vars_json` workflow input because dispatch
inputs are visible in GitHub.

## Install the CloudWatch Agent

The EC2 instance profile must include the AWS-managed
`CloudWatchAgentServerPolicy`. The playbook targets every host exposed by the
selected inventory and publishes CPU, memory, swap, filesystem, inode, disk
I/O, network, TCP, and process-state metrics to the `CWAgent` namespace:

```bash
ansible-playbook playbooks/ubuntu-cloudwatch-agent.yaml
```

Limit the run with `cloudwatch_agent_hosts`. Per-process metrics can be enabled
with command-line regular expressions through
`cloudwatch_agent_procstat_patterns`:

```bash
ansible-playbook playbooks/ubuntu-cloudwatch-agent.yaml \
  -e '{"cloudwatch_agent_hosts":"signoz","cloudwatch_agent_procstat_patterns":["clickhouse-server","signoz-otel-collector"]}'
```

## Migrate the legacy dev SigNoz deployment to Foundry

Read the `replica` and `shard` values from the existing ClickHouse
`<macros>` configuration. First generate the Foundry manifests while leaving
the current deployment running:

```bash
ansible-playbook playbooks/signoz-migrate-foundry.yaml \
  -e signoz_clickhouse_replica=example01-01-1 \
  -e signoz_clickhouse_shard=01
```

Review `/home/ubuntu/signoz-foundry/pours/deployment/` on the SigNoz host,
especially image versions and the reused volume names. The playbook carries
the 30-day ClickHouse system-log retention settings into the Foundry
configuration. It retains Foundry's generated ingester configuration without
adding custom telemetry exporters. It does not copy the complete legacy
ClickHouse or OTel Collector configuration. Then schedule downtime and perform
the cutover:

```bash
ansible-playbook playbooks/signoz-migrate-foundry.yaml \
  -e signoz_clickhouse_replica=example01-01-1 \
  -e signoz_clickhouse_shard=01 \
  -e signoz_migration_cutover=true
```

Override `signoz_zookeeper_volume`, `signoz_clickhouse_volume`, or
`signoz_sqlite_volume` if `docker volume ls` shows different legacy names.

The cutover command is safe to re-run after migration. On the first cutover it
stops the legacy stack and verifies that its volumes are detached. On later
runs it recognizes the active Foundry deployment and force-recreates its
services so regenerated configuration files are loaded.

The migration playbook also maintains the Nginx reverse proxy and Let's
Encrypt certificate for `dev-signoz.chymdy.co`. Override `signoz_domain` and
`signoz_letsencrypt_email` when using a different hostname or ACME account.

## Update the Foundry-managed dev SigNoz deployment

Generate the candidate manifests and review the image list without changing
the running containers:

```bash
ansible-playbook playbooks/signoz-update-foundry.yaml
```

After reviewing the SigNoz release notes and candidate images, apply the
update:

```bash
ansible-playbook playbooks/signoz-update-foundry.yaml \
  -e signoz_update_apply=true
```

Each run saves the previous casting, Compose manifest, and container/image
metadata under `/home/ubuntu/signoz-foundry/update-history/`. It then renders
`templates/signoz/casting.yaml.j2` from the repository before forging the
candidate manifests, so the ClickHouse system-log retention and legacy volume
mappings remain source-controlled. Keep the update playbook's
casting variables aligned with the migration playbook, or override them with
`-e` when needed. The update never deletes the ClickHouse, ZooKeeper, or SQLite
volumes.

The casting limits ClickHouse background merges for the 8-vCPU, 32-GiB dev
host to a two-thread pool with two concurrent merge/mutation operations and a
4-GiB automatic merge-size cap. Background merge and mutation memory has a
soft limit of 25% of RAM (approximately 8 GiB on this host). Override
`signoz_clickhouse_background_pool_size`,
`signoz_clickhouse_background_merges_mutations_concurrency_ratio`,
`signoz_clickhouse_merges_mutations_memory_usage_to_ram_ratio`, or
`signoz_clickhouse_max_bytes_to_merge_at_max_space_in_pool` when the host is
resized. Lowering the pool or concurrency requires ClickHouse to restart.
