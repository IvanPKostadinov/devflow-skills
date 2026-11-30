# <Platform>: <feature name>

How <feature> works on <Platform> itself, independent of the product. Read YYYY-MM-DD.

## In short

<2–4 sentences: what the feature is, who it's for, the main constraints.>

## In the platform's own UI

- **Where:** <area → section → field>
- **Behavior:** <options, defaults, which fields appear or disappear, dependencies on other settings>
- **Limits:** <min / max, allowed values, regions, account eligibility>

## In the API

| | |
|---|---|
| **Endpoint(s)** | `<METHOD> /<path>` |
| **Fields** | `<field>`: <type, allowed values, required when …> |
| **Validation and errors** | <notable error codes or messages> |
| **API version** | <version the docs describe> |

## Gotchas

- <differences between the API and the platform's UI, deprecated fields, beta or allowlisted features>

## How it maps to the product

- <which repo and file calls this API today, e.g. `api/src/integrations/<platform>/...`; what is already supported and what is missing>

## Sources

- [<page title>](<url>), read YYYY-MM-DD

<!--
Official sources to start from: the API docs and product help the profile lists for this platform under "External platforms".
-->
