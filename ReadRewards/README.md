# ReadRewards - Incentivized Reading Platform

## Overview
ReadRewards transforms reading into a rewarding experience by tracking your reading journey on the blockchain and awarding RRP tokens for every book you complete. Join book clubs, build reading streaks, and earn while you learn.

## Features

### 📚 Reading Tracking
- Log completed books across multiple genres
- Track total pages read and books finished
- Build your reader level and reading streaks
- Automatic token rewards for book completion

### 👥 Book Clubs
- Create themed reading clubs with specific goals
- Set collective page targets and durations
- Build reading communities on-chain
- Coordinate group reading challenges

### 💎 Token Rewards
- **Fiction**: 3 RRP per book
- **Nonfiction**: 4 RRP per book
- **Biography**: 4.5 RRP per book
- **Technical**: 5.5 RRP per book

## Smart Contract Functions

### Public Functions
- `log-book-completion` - Record a finished book and earn tokens
- `create-book-club` - Start a new book club with reading goals
- `join-book-club` - Become a member of an existing book club
- `update-reader-handle` - Set or change your reader username

### Read-Only Functions
- `check-points` - View your RRP token balance
- `get-reader-stats` - Access your reading statistics
- `get-reading-log` - Retrieve details of logged books
- `get-club-details` - View book club information
- `get-membership` - Check book club membership status

### Admin Functions
- `review-reading-log` - Verify and approve book completion logs

## Getting Started

1. Deploy the contract to Stacks blockchain
2. Set your reader handle with `update-reader-handle`
3. Start logging completed books with `log-book-completion`
4. Join or create book clubs to read with others

## Token Details
- **Name**: ReadRewards Point
- **Symbol**: RRP
- **Max Supply**: 90,000 RRP
- **Decimals**: 6

## Example Usage

```clarity
;; Log a completed book
(contract-call? .readrewards log-book-completion "fiction" "The Great Gatsby" "F. Scott Fitzgerald" u180)

;; Create a book club
(contract-call? .readrewards create-book-club "Classic Literature Club" "Read 10 classic novels together" u3000 u6)

;; Join a book club
(contract-call? .readrewards join-book-club u1)
```

## Reader Level Progression
Your reader level increases based on pages read:
- Reader Level = 1 + (Total Pages Read ÷ 200)

Higher levels unlock recognition and may provide access to exclusive book clubs.

## Benefits
- **Motivation**: Earn rewards for reading
- **Community**: Connect with fellow readers
- **Tracking**: Permanent record of your reading journey
- **Goals**: Set and achieve reading objectives
- **Verification**: Blockchain-backed reading credentials

## Use Cases
- Personal reading challenges
- Book club coordination
- Educational reading programs
- Library reward systems
- Reading habit building

