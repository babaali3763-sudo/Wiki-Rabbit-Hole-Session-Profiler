# Wiki-Rabbit-Hole-Session-Profiler

Maps the journey from 'quick fact check' to Byzantine Empire at 3 AM.

## Overview

The Wiki-Rabbit-Hole-Session-Profiler is a blockchain-based system that tracks and analyzes the meandering paths users take during research sessions. Built on the Stacks blockchain using Clarity smart contracts, this project helps users understand how they drift from their original research intent into fascinating but unrelated topics.

## Problem Statement

Have you ever opened a browser to look up one simple fact, only to find yourself hours later reading about something completely unrelated? This phenomenon, known as "going down a wiki rabbit hole," is both a blessing and a curse of the internet age. While it leads to serendipitous learning, it can also derail productivity and leave you wondering: "What was I even looking for?"

## Solution

This smart contract system provides two core functionalities:

### 1. Tab Ancestry Tree Constructor
Builds a complete genealogy of how you navigated from your starting point to your current topic. It tracks:
- The sequence of topics visited
- Branching points where research diverged
- Time spent on each topic
- Connections between related topics

### 2. Original Intent Recovery Protocol
Attempts to help users remember what they were actually researching by:
- Recording the initial search query or topic
- Tracking deviation metrics
- Providing breadcrumb trails back to the original intent
- Analyzing patterns in research drift

## Architecture

The system consists of two independent Clarity smart contracts:

- **tab-ancestry-tree-constructor.clar**: Manages the tree structure of browsing sessions and topic relationships
- **original-intent-recovery-protocol.clar**: Handles intent tracking and recovery mechanisms

## Features

- **Session Tracking**: Record complete browsing sessions with timestamps
- **Topic Genealogy**: Build hierarchical relationships between topics
- **Deviation Analysis**: Measure how far you've strayed from your original goal
- **Pattern Recognition**: Identify common rabbit hole triggers
- **Intent Preservation**: Store and retrieve original research goals
- **Decentralized Storage**: All data stored on-chain for transparency and permanence

## Use Cases

1. **Academic Research**: Track research pathways for citation and methodology documentation
2. **Personal Knowledge Management**: Understand your learning patterns and information consumption habits
3. **Productivity Analysis**: Measure research efficiency and identify distraction patterns
4. **Educational Tools**: Help students develop better research discipline
5. **Content Creation**: Map content inspiration journeys for creative projects

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Version Control**: Git & GitHub

## Getting Started

### Prerequisites

- Clarinet installed ([Installation Guide](https://docs.hiro.so/clarinet/installation))
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/babaali3763-sudo/Wiki-Rabbit-Hole-Session-Profiler.git

# Navigate to project directory
cd Wiki-Rabbit-Hole-Session-Profiler

# Install dependencies
npm install
```

### Running Tests

```bash
# Check contract syntax
clarinet check

# Run tests
npm test
```

### Deployment

```bash
# Deploy to devnet
clarinet integrate

# Deploy to testnet (configure settings/Testnet.toml first)
clarinet deploy --testnet
```

## Contract Functions

### Tab Ancestry Tree Constructor

- `create-session`: Initialize a new browsing session
- `add-topic-node`: Add a visited topic to the session tree
- `link-topics`: Create parent-child relationship between topics
- `get-session-tree`: Retrieve complete session genealogy
- `calculate-depth`: Determine how deep the rabbit hole goes

### Original Intent Recovery Protocol

- `record-intent`: Store the original research goal
- `update-current-topic`: Track current focus
- `calculate-deviation`: Measure drift from original intent
- `get-breadcrumb-trail`: Retrieve path back to starting point
- `suggest-refocus`: Recommend returning to original goal

## Data Structures

- **Session**: Unique identifier, start time, original intent, current status
- **Topic Node**: Topic name, timestamp, parent reference, depth level
- **Intent Record**: Original query, category, priority level
- **Deviation Metrics**: Distance from intent, time elapsed, topic count

## Security Considerations

- Only session owners can modify their data
- Read operations are public for transparency
- Input validation on all user-submitted data
- Gas optimization for cost-effective operations

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Future Enhancements

- Integration with browser extensions
- Machine learning for pattern prediction
- Social features for sharing interesting rabbit holes
- Gamification of focused research
- Cross-platform synchronization

## License

This project is open source and available under the MIT License.

## Acknowledgments

Inspired by everyone who's ever started researching tax deductions and ended up reading about medieval siege warfare at 3 AM.

## Contact

Project Link: [https://github.com/babaali3763-sudo/Wiki-Rabbit-Hole-Session-Profiler](https://github.com/babaali3763-sudo/Wiki-Rabbit-Hole-Session-Profiler)

---

*"Not all who wander are lost, but all who browse Wikipedia definitely are."*
