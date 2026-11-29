# Zabbix 7.4 configuration (draft)

1. In a lab, configure a Windows service item using `service.info[ExampleService,state]` at a 60-second interval. Replace ExampleService with an approved service name.
2. Create a trigger for three consecutive non-running samples, for example `count(/LAB-WINDOWS/service.info[ExampleService,state],#3,"ne",0)=3 and count(/LAB-WINDOWS/service.info[ExampleService,state],#3)=3`. Adapt the host and item key. Running is state 0; review transitional and missing-data behavior separately.
3. Configure an action restricted to the specific host and trigger. Use one recovery operation on problem creation, not repeated escalation. Execute only a fixed, reviewed command on the monitored host using the supported agent execution mechanism. Restrict agent AllowKey to that command; never enable unrestricted system.run.
4. Verify service state through subsequent item samples. Configure recovery notifications separately; a command exit code alone is not proof of recovery.
5. Test stopped, running, disabled, access-denied and cooldown scenarios before enabling production actions. Disable the action to roll back.

Optional n8n notification integration is planned, not included yet.
