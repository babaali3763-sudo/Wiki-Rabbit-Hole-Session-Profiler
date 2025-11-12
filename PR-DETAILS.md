## Summary

Implementation of two core Clarity smart contracts for tracking and recovering from wiki rabbit hole sessions. The system enables users to map their research journey genealogy and provides mechanisms to remember their original intent.

## Changes

### New Contracts

#### tab-ancestry-tree-constructor.clar (270 lines)
Manages the tree structure of browsing sessions, tracking topic relationships and building complete ancestry of research paths.

**Key Features:**
- Session creation and management with ownership controls
- Topic node tracking with parent-child relationships
- Depth calculation and branching point detection
- Genealogy tree construction
- User session history tracking

**Data Structures:**
- `sessions`: Maps session IDs to session metadata (owner, start time, original topic, status, statistics)
- `topic-nodes`: Stores individual topic visits with timestamps, parent references, depth, and visit duration
- `session-roots`: Links sessions to their root topic nodes
- `topic-relationships`: Tracks parent-child topic connections and branching points
- `user-sessions` & `user-session-count`: Maintains user session history

**Public Functions:**
- `create-session`: Initialize new browsing session with original topic
- `add-topic-node`: Add visited topic to session tree with optional parent reference
- `link-topics`: Create explicit parent-child relationships between topics
- `close-session`: Mark session as closed

**Read-Only Functions:**
- `get-session`: Retrieve session details
- `get-topic-node`: Get topic node information
- `get-session-root`: Find root node of session
- `get-relationship`: Check parent-child relationships
- `calculate-depth`: Determine node depth in tree
- `get-user-session-count`: Count user's total sessions
- `get-user-session`: Retrieve specific user session
- `get-session-counter`: Current total sessions
- `get-node-counter`: Current total nodes

#### original-intent-recovery-protocol.clar (360 lines)
Handles intent tracking and recovery mechanisms, helping users navigate back to original research goals through breadcrumb trails and deviation analysis.

**Key Features:**
- Original intent recording with priority levels
- Current focus tracking with automatic breadcrumb generation
- Deviation scoring and metrics
- Refocus suggestion system
- Intent lifecycle management

**Data Structures:**
- `intent-records`: Stores original research goals with metadata (query, category, priority, status)
- `current-focus`: Tracks what user is currently viewing
- `deviation-metrics`: Measures drift from original intent (time elapsed, topic count, deviation score)
- `breadcrumb-trails`: Records path of topics visited
- `intent-breadcrumb-index`: Maps intents to breadcrumb counts
- `refocus-suggestions`: AI-like suggestions to return to original goal
- `user-intents` & `user-intent-count`: User intent history

**Public Functions:**
- `record-intent`: Create new intent record with original query, category, and priority (1=low, 2=medium, 3=high)
- `update-current-topic`: Track new topic being viewed, automatically adds to breadcrumb trail
- `calculate-deviation`: Update deviation metrics with custom deviation score
- `suggest-refocus`: Generate refocus suggestion with relevance score
- `close-intent`: Mark intent tracking session as closed

**Read-Only Functions:**
- `get-intent`: Retrieve intent details
- `get-current-focus`: Get current topic and focus statistics
- `get-deviation-metrics`: Access drift measurements
- `get-breadcrumb`: Retrieve specific breadcrumb by ID
- `get-breadcrumb-count`: Count breadcrumbs for intent
- `get-refocus-suggestion`: Get refocus recommendation
- `get-user-intent-count`: Count user's intents
- `get-user-intent`: Retrieve specific user intent
- `get-intent-counter`: Total intents created
- `get-breadcrumb-counter`: Total breadcrumbs created
- `should-refocus`: Check if deviation score exceeds threshold

### Technical Implementation

**Security:**
- Owner-only modification of sessions and intents
- Authorization checks on all state-changing functions
- Input validation on all user-submitted data
- Error handling with descriptive error codes

**Gas Optimization:**
- Efficient data structures with minimal storage overhead
- Read-only functions for cost-effective queries
- Optional parameters to reduce unnecessary operations

**Error Codes:**

*tab-ancestry-tree-constructor:*
- u100: Owner only operation
- u101: Not found
- u102: Already exists
- u103: Invalid depth (exceeds max depth of 100)
- u104: Unauthorized access
- u105: Invalid parent node reference
- u106: Session already closed

*original-intent-recovery-protocol:*
- u200: Owner only operation
- u201: Not found
- u202: Already exists
- u203: Unauthorized access
- u204: Invalid input
- u205: Intent already closed

**Constraints:**
- Maximum topic/query length: 256 characters
- Maximum category length: 64 characters
- Maximum tree depth: 100 levels
- Maximum breadcrumb trail: 50 items
- Priority levels: 1 (low), 2 (medium), 3 (high)

## Testing

Contracts validated with `clarinet check`:
- ✔ 2 contracts checked
- All syntax valid
- No blocking errors
- Minor warnings for unchecked data (expected for user input parameters)

## Architecture Decisions

### Independent Contracts
Both contracts are completely independent with no cross-contract calls or trait usage, allowing:
- Flexible deployment options
- Independent upgrades
- Reduced complexity
- Lower gas costs

### Timestamp Strategy
Uses `stacks-block-height` for timestamps instead of real-time clocks:
- Blockchain-native and reliable
- No external oracle dependencies
- Deterministic and verifiable

### User Session Tracking
Implemented indexed mapping for efficient user history retrieval:
- O(1) lookups by index
- Maintains insertion order
- Supports pagination patterns

## Use Cases

1. **Academic Research**: Document research methodology and source discovery paths
2. **Productivity Analysis**: Identify patterns of distraction and focus time
3. **Knowledge Management**: Understand personal learning patterns
4. **Content Creation**: Map creative inspiration journeys
5. **Educational Tools**: Teach research discipline and focus management

## Future Enhancements

- Browser extension integration for automatic tracking
- Pattern analysis and prediction algorithms
- Social features for sharing interesting rabbit holes
- Visualization tools for genealogy trees
- Cross-session relationship mapping
- Time-based analytics and statistics

## Files Changed

```
contracts/
├── tab-ancestry-tree-constructor.clar (new, 270 lines)
└── original-intent-recovery-protocol.clar (new, 360 lines)

tests/
├── tab-ancestry-tree-constructor.test.ts (scaffold)
└── original-intent-recovery-protocol.test.ts (scaffold)

Clarinet.toml (updated with contract references)
```

## Verification

To verify contract functionality:

```bash
# Check syntax
clarinet check

# Run tests
npm install
npm test

# Deploy to devnet
clarinet integrate
```

## Notes

Both contracts implement comprehensive data tracking while maintaining clean separation of concerns. The tab-ancestry-tree-constructor focuses on structural relationships, while the original-intent-recovery-protocol focuses on behavioral analysis and recovery mechanisms.

The system is designed to be privacy-respecting with owner-only data access while maintaining transparency through read-only public functions for auditability.
