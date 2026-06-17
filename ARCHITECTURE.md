# Architecture — Vehicle Data Matching

```mermaid
flowchart LR
    A[DVLA Data] --> D[dbt Staging]
    B[SMMT Data] --> D
    C[Thatcham Data] --> D
    D --> E[Cross Join]
    E --> F[Weighted Scoring]
    F --> G[Ranked Matches]
```

## Components

- **DVLA Data** — Vehicle registration data from DVLA
- **SMMT Data** — Manufacturer and model data from SMMT
- **Thatcham Data** — Vehicle security and repair group data from Thatcham
- **dbt Staging** — Standardises and cleans each source into a common format
- **Cross Join** — Generates all possible match candidates across sources
- **Weighted Scoring** — Applies configurable weights to matching attributes
- **Ranked Matches** — Final output ranked by match confidence score
