# Zabbix Smart Self-Healing

Projeto experimental da 11 Consultoria para recuperação automática de serviços Windows monitorados pelo Zabbix. A arquitetura prevê coleta de estado, trigger, ação restrita e confirmação da recuperação pela coleta seguinte.

**Status:** desenvolvimento, sem versão estável. Compatibilidade alvo: Zabbix 7.4 e Windows PowerShell 5.1. O código precisa ser validado em laboratório.

O [template experimental Zabbix 7.4](templates/zabbix-7.4.yaml) monitora um serviço Windows por host. Configure a ação de recuperação separadamente em laboratório.

Consulte [configuração do Zabbix](docs/zabbix-configuration.md), [segurança](SECURITY.md) e [contribuição](CONTRIBUTING.md). Licença MIT.

O [motor experimental](scripts/Invoke-SelfHealing.ps1) está disponível. Consulte a [instalação em laboratório](docs/installation.md) e o [exemplo de configuração](examples/config.json). Ainda não foi executado em laboratório.
