# AI Customer Support Hub

A blockchain-based smart contract system for omnichannel customer support with AI-powered ticketing, intelligent triage, LLM-driven routing, and comprehensive analytics.

## Overview

AI Customer Support Hub leverages Clarity smart contracts to provide transparent, immutable infrastructure for managing customer support operations. The system enables organizations to process support tickets from multiple channels, automatically classify intents, route based on SLA requirements, retrieve knowledge, execute actions, and draft intelligent responses—all on a decentralized blockchain platform.

## Core Features

### Omnichannel Ticketing
- Multi-channel ticket ingestion (email, chat, social media, phone)
- Unified ticket tracking with unique identifiers
- Channel-specific metadata and context preservation
- Real-time ticket status updates

### LLM Triage & Classification
- Automated intent classification using AI models
- Priority scoring based on urgency and sentiment
- Category assignment for efficient routing
- Confidence scoring for classification accuracy

### Intelligent Routing
- SLA-based ticket assignment to agents
- Skill-based routing matching ticket requirements
- Load balancing across available agents
- Escalation workflows for high-priority cases

### Knowledge & Actions
- Knowledge base article retrieval and ranking
- Tool execution for automated responses
- Response drafting with LLM assistance
- Action logging for audit trails

## Smart Contracts

### ingest-and-routing
Handles ticket ingestion, intent classification, and SLA-based routing:
- **Ticket Management**: Create, update, and track support tickets from all channels
- **Intent Classification**: Store AI-powered intent predictions with confidence scores
- **Priority Scoring**: Calculate and assign priority levels based on multiple factors
- **Agent Routing**: Match tickets to agents based on skills, availability, and SLA
- **SLA Tracking**: Monitor response and resolution times against targets

### assistant-and-actions
Manages knowledge retrieval, tool execution, and response generation:
- **Knowledge Base**: Store and retrieve support articles with relevance scoring
- **Response Drafting**: Generate and store AI-drafted responses for agent review
- **Tool Execution**: Log automated actions taken on tickets (refunds, account updates, etc.)
- **Agent Actions**: Track manual actions and decisions by support agents
- **Quality Metrics**: Store response quality scores and feedback

## Technical Architecture

### Data Structure
- Immutable audit trail for all ticket interactions
- Efficient uint-based indexing for tickets, agents, and knowledge articles
- Principal-based access control for agents and administrators
- Timestamp tracking for SLA monitoring

### Access Control
- Admin functions restricted to contract deployer
- Agent-specific permissions for ticket handling
- Public read access for transparency
- Hierarchical routing based on agent tiers

## Use Cases

1. **Enterprise Support Operations**: Manage high-volume support tickets with automated triage
2. **SaaS Customer Success**: Route tickets based on subscription tiers and SLA commitments
3. **E-commerce Support**: Handle order inquiries, returns, and refunds with automated actions
4. **Multi-brand Support**: Centralize support across multiple brands with unified analytics
5. **Compliance & Auditing**: Maintain immutable records of all customer interactions

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development tool
- [Node.js](https://nodejs.org/) - JavaScript runtime for testing
- Git - Version control

### Installation

```bash
git clone <repository-url>
cd AI-Customer-Support-Hub
clarinet check
```

### Running Tests

```bash
npm test
```

### Deployment

Deploy to Stacks testnet:
```bash
clarinet integrate
```

Deploy to Stacks mainnet:
```bash
clarinet deploy --mainnet
```

## Contract Interaction

### Create Support Ticket
```clarity
(contract-call? .ingest-and-routing create-ticket
  "email"
  "customer@example.com"
  "Cannot access account"
  "urgent"
  u1698765432)
```

### Classify Intent
```clarity
(contract-call? .ingest-and-routing classify-intent
  u1
  "account-access"
  u85
  u1698765432)
```

### Draft Response
```clarity
(contract-call? .assistant-and-actions draft-response
  u1
  "Thank you for contacting support..."
  u90
  u1698765432)
```

## Development

### Project Structure
```
AI-Customer-Support-Hub/
├── contracts/              # Clarity smart contracts
│   ├── ingest-and-routing.clar
│   └── assistant-and-actions.clar
├── tests/                 # Contract test files
├── settings/              # Network configuration
├── Clarinet.toml          # Project configuration
└── package.json           # Dependencies
```

### Testing Strategy
- Unit tests for individual contract functions
- Integration tests for ticket lifecycle workflows
- Performance tests for high-volume scenarios
- Edge case testing for error handling

## Security Considerations

- All state-changing functions verify caller authorization
- Input validation on all public functions
- Agent permissions enforced for ticket operations
- Rate limiting on ticket creation to prevent spam
- Immutable audit logs prevent tampering

## Metrics & Analytics

Track key support metrics on-chain:
- Average response time
- Resolution time by category
- Agent performance scores
- Customer satisfaction ratings
- SLA compliance rates
- Knowledge base effectiveness

## Roadmap

- [ ] Phase 1: Core ticket ingestion and routing infrastructure
- [ ] Phase 2: AI classification and intelligent routing
- [ ] Phase 3: Knowledge base and response automation
- [ ] Phase 4: Advanced analytics and reporting
- [ ] Phase 5: Multi-language support and global deployment

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet check`
5. Submit a pull request with detailed description

## License

MIT License - see LICENSE file for details

## Contact

For questions, issues, or collaboration opportunities, please open an issue on GitHub.

## Acknowledgments

Built with Clarity for the Stacks blockchain, enabling transparent and auditable AI-powered customer support operations.
