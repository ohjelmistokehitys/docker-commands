# Observability and logs

Observability helps a team understand what a system is doing and investigate
unexpected behavior. Logs record events; metrics summarize measurements over
time; and traces show how a request moves through connected services. These
signals complement one another.

Useful logs include enough context to explain an event, use consistent
timestamps and severity levels, and avoid sensitive information. Centralizing
logs can make it easier to search across services, but access and retention
should be managed thoughtfully.

Monitoring and alerts turn signals into timely feedback. Alerts should focus on
actionable conditions and include enough context for someone to investigate,
rather than notifying on every unusual event.

Further reading: [OpenTelemetry: Observability primer](https://opentelemetry.io/docs/concepts/observability-primer/)
