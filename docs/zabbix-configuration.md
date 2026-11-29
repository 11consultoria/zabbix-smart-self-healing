# Zabbix 7.4 configuration

## Import and monitor

1. In a Zabbix 7.4 lab, go to **Data collection → Templates → Import** and select [zabbix-7.4.yaml](../templates/zabbix-7.4.yaml). Review the preview with **Create new** enabled and **Delete missing** disabled.
2. Link **Windows Services by Smart Self-Healing** to a Windows lab host with a passive Zabbix Agent or Agent 2 interface. Set the host macro `{$SELFHEALING.SERVICE}` to the internal name of one approved service. For example, use the `Name` field from `Get-Service`. Choose a name supported by the recovery script (1–128 letters, digits, underscores, periods or hyphens).
3. In **Monitoring → Latest data**, confirm that `service.info[{$SELFHEALING.SERVICE},state]` returns state `0` (Running) for the selected service. Resolve any duplicate item key from another template before relying on this trigger.

The item polls every minute. Three consecutive received samples of `6` (Stopped) open one High problem. A subsequent `0` closes it. Transitional states, unknown state, a missing service (`255`), and unavailable data never count as Stopped. An open problem stays open until Running is observed. Check agent availability separately when data goes missing.

## Configure the recovery action separately

1. Follow the [lab installation guide](installation.md). Put the same service name in `AllowedServices` in `config.json` and verify the script under the agent's dedicated account.
2. Under **Alerts → Scripts**, create a script with scope **Action operation**, type **Script**, and **Execute on → Zabbix agent**. Use this exact command, replacing `ExampleService` with the approved literal name. If Windows is installed elsewhere, use its absolute PowerShell path and match it in the rule below.

   ```text
   C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -NonInteractive -File C:\ProgramData\11Consultoria\SelfHealing\Invoke-SelfHealing.ps1 -ServiceName ExampleService
   ```

3. Apply the [agent configuration example](../examples/agent-config.conf) to the lab host. Keep the exact command and `nowait` mode, then deny remaining `system.run` keys. Check rule order across included files and restart the agent. Restrict access to the agent to the authorized Zabbix server or proxy and use TLS.
4. Under **Alerts → Actions → Trigger actions**, create a disabled action. Require both the specific lab host and its inherited stopped-service trigger (AND). Under **Operations**, add the script with **Current host** as the target and set steps **1–1**. Use **Recovery operations** for an optional recovery notification. Review existing actions that could also match the trigger before enabling the new action.
5. Enable the action in the lab while the service is Running. Stop the service and verify one action invocation, the corresponding JSONL entry, and a subsequent Running sample that closes the problem. Disable the action to roll back. Remove the exact agent rule and restart the agent to revoke permission for future calls.

## Execution permissions

Use a dedicated, non-administrator agent identity with permission to query and start the approved service. Keep the PowerShell script and allowlist administrator-owned with read access for the agent. Protect the installation directory and its parents from untrusted writers. The engine writes temporary, state, and log files in the same directory. Grant only the data-file access and file-creation rights it needs, and avoid parent-directory delete-child rights or inherited permissions that let the agent modify, replace, or remove the script or allowlist. Keep the host, macro, trigger, command literal and allowlist entry aligned when changing services.

The agent launches the command in the background with `nowait`. Use the JSONL log to diagnose the attempt and the monitored state to confirm recovery. The engine enforces a five-minute cooldown and at most three attempts per rolling hour per service. A persistent problem does not schedule another attempt.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| No state in Latest data | Check the passive interface, TLS, agent access rules and any duplicate key. |
| State is 255 | Check the internal service name in the host macro. |
| Problem opens without an action | Check host and trigger conditions, action status, and the action log. |
| Agent denies the command | Compare the literal script command with the exact `AllowKey` entry, then check rule order and whether the agent was restarted. |
| Service stays stopped | Inspect `events-<service>.jsonl` for cooldown, attempt limit, disabled startup, or service permissions. An early rejection can occur before the engine opens its service log, so check agent logs and test under the execution identity. |

Before production use, verify import, recovery and denial of unapproved commands in an isolated lab. This template is experimental.

Official references: [template export format](https://www.zabbix.com/documentation/7.4/en/manual/xml_export_import/templates), [Windows service states](https://www.zabbix.com/documentation/7.4/en/manual/config/items/itemtypes/zabbix_agent/win_keys), [remote commands](https://www.zabbix.com/documentation/7.4/en/manual/config/notifications/action/operation/remote_command) and [agent restrictions](https://www.zabbix.com/documentation/7.4/en/manual/config/items/restrict_checks).
