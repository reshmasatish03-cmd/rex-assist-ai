
# REX Assist AI

## Project Overview

REX Assist AI is an enterprise AI business assistant developed for REX Enterprises, a fictional company.

The application automates business enquiries, retrieves company policies, accesses business records and prepares sensitive actions for human approval.

Developed as Project 3 for the GoGo Analytica AI Internship technical assessment.

## Key Features

- Business message classification
- HR, Finance, Procurement and Customer Service support
- Retrieval-Augmented Generation (RAG)
- Policy references and contradiction detection
- Model Context Protocol (MCP) integration
- Invoice and purchase order lookup
- Human approval workflow
- Simulated payment execution
- Missing information detection
- Protection against prompt injection and unauthorized actions

## Technology Stack

| Component | Technology |
|---|---|
| Frontend | n8n Hosted Chat |
| Backend | n8n Workflows |
| AI | OpenAI |
| Database | Supabase PostgreSQL |
| Vector Store | Supabase pgvector |
| Knowledge Retrieval | RAG |
| Tool Integration | MCP |
| Version Control | GitHub |

## System Architecture

User → n8n Chat Interface → AI Agent → Business Tools → Supabase Database

The AI agent selects appropriate tools based on the user's intent. Sensitive payment requests are routed to a separate human approval workflow before simulated execution.

## Policy Conflict Management

The system contains intentionally contradictory fictional policies.

For example:

- FIN-001: Purchases exceeding OMR 500 require Finance Manager approval.
- PRC-001: Purchases up to OMR 1,000 require only Procurement Manager approval.

When a contradiction is detected, the assistant identifies the relevant policies and recommends human review instead of independently overriding them.

## Human Approval

Payment requests can have the following statuses:

- PENDING
- ON_HOLD
- APPROVED
- REJECTED
- EXECUTED
- FAILED

Eligible approved requests can trigger simulated payment execution. The database prevents execution of requests that are on hold or otherwise ineligible.

No real financial transactions are performed.

## Testing and Evaluation

The original agent was evaluated using 30 sample messages covering business enquiries, policy contradictions, incomplete requests and security challenges.

Initial results:

- Passed: 18
- Partially passed: 7
- Failed: 5

The agent instructions were subsequently improved and selected scenarios were retested.

## AI Approach Comparison

A matched comparison using 10 sample messages evaluated Direct RAG and Agentic RAG.

| Metric | Direct RAG | Agentic RAG |
|---|---:|---:|
| Full task success | 60% | 90% |
| Average execution time | 3.93 sec | 8.34 sec |
| Average reported tokens | 3,214 | 4,101 |
| Estimated cost/message | $0.00096 | $0.00123 |

Cost estimates use an illustrative blended token rate, not actual billing. Nested workflow usage may be excluded.

Agentic RAG is recommended for enterprise operations because it supports business record retrieval, multiple tools and human approval. Direct RAG is more efficient for simple policy questions.

## Setup Instructions

1. Create a Supabase project.
2. Run database_setup.sql in the SQL Editor of the new project.
3. Import the n8n JSON workflows.
4. Configure OpenAI and Supabase credentials securely.
5. Configure workflow references and MCP connections.
6. Ingest the fictional company policies.
7. Activate the required workflows.
8. Access the application through the n8n hosted chat interface.

## Security and Privacy

- Uses fictional company data.
- Requires human approval for sensitive actions.
- API keys and passwords are excluded from the repository.
- Database access is restricted to the trusted backend.
- Payment execution is simulated.

## Live Demo

https://reshma8.app.n8n.cloud/webhook/3b2cfada-68ee-49de-ba16-078cc8f7adb8/chat

Authentication is required. Demo credentials will be
provided privately to the evaluators.

## Limitations and Future Improvements

- The current interface uses n8n Hosted Chat.
- AI-generated responses may occasionally be inaccurate.
- The improved agent requires a complete regression test.
- Production-level authentication and authorization would require further development.
- Additional business tools and a custom frontend could be introduced.

## Development Approach

AI-assisted development was used for workflow configuration, SQL generation, debugging and documentation. The application was configured, integrated and tested as a functional MVP.

## Author

Reshma Satish

AI Engineering | Business Analysis | Intelligent Automation
