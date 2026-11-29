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

- Read the [Zabbix configuration draft](docs/zabbix-configuration.md).
- Review the [security guidance](SECURITY.md).
- Validate the configuration in an isolated Windows lab before production.

## Project status

Experimental documentation-first project. Target: Zabbix 7.4 and Windows PowerShell 5.1. No stable release or validated distributable recovery script yet.

Planned: allowlisted recovery script, cooldown, bounded attempts, event logging, lab tests and optional n8n integration.

## Community

See [contribution guidelines](CONTRIBUTING.md) and [changelog](CHANGELOG.md).

## License

[MIT](LICENSE). Original project components only.
