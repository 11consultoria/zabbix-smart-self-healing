# Zabbix Smart Self-Healing

![License](https://img.shields.io/badge/license-MIT-blue)
![Status](https://img.shields.io/badge/status-experimental-orange)
![Zabbix](https://img.shields.io/badge/Zabbix-7.4%20target-red)

[Português (Brasil)](README.pt-BR.md)

An open-source initiative by [11 Consultoria](https://11consultoria.com.br) to help IT teams automate Windows service recovery using Zabbix.

## Motivation

Small IT teams need practical, auditable recovery workflows without unrestricted remote execution. This project aims to document a repeatable approach.

## Architecture

```mermaid
flowchart TD
 A[Windows service monitoring] --> B[Zabbix trigger]
 B --> C[Restricted recovery action]
 C --> D[Verify service state via monitoring]
 D --> E[Recovery notification]
```

## Getting started

- Import the experimental [Zabbix 7.4 template](templates/zabbix-7.4.yaml) in a lab.
- Read the [Zabbix configuration and recovery action guide](docs/zabbix-configuration.md).
- Review the [security guidance](SECURITY.md).
- Validate the configuration in an isolated Windows lab before production.

## Project status

Experimental documentation-first project. Target: Zabbix 7.4 and Windows PowerShell 5.1. No stable release. An experimental [recovery script](scripts/Invoke-SelfHealing.ps1) is available but has not been runtime-tested.

Implemented in prototype: allowlist, cooldown, bounded attempts, per-service mutex and JSONL logging. Pending: lab tests and optional n8n integration.

See [lab installation](docs/installation.md) and [example configuration](examples/config.json).

## Community

See [contribution guidelines](CONTRIBUTING.md) and [changelog](CHANGELOG.md).

## License

[MIT](LICENSE). Original project components only.
