# Pharos Skill Pay

## What Is This?

Pharos Skill Pay is a smart contract deployed on the Pharos blockchain that acts as a payment skill for AI agents.

On Pharos, agents are programs that can think, make decisions, and take actions on-chain. For an agent to be useful in the real world, it needs to be able to handle money — send payments, check balances, split bills across multiple people. That is exactly what this skill provides.

Think of it as a payment module that any agent can plug into and use immediately, without having to build payment logic from scratch.

---

## Why It Matters

Right now, every developer building an agent on Pharos has to figure out payments on their own. There is no standard. That means duplicated work, inconsistent behavior, and agents that cannot easily talk to each other.

Pharos Skill Pay solves that by giving the ecosystem a single, well-tested, reusable payment interface. When agents share the same payment skill, they can compose — one agent can trigger a payment through another, split costs, verify balances, and confirm transactions, all without custom integration work.

This is what the Pharos AI Agent economy needs at its foundation.

---

## What It Can Do

**Send a payment**
An agent can send PROS tokens to any wallet address. It can attach a memo — a short note describing what the payment is for — which gets recorded on-chain.

**Send to multiple people at once**
An agent can send PROS to a list of addresses in a single transaction. This is useful for splitting payments, distributing rewards, or paying multiple service providers at the same time. Any leftover funds are automatically returned to the sender.

**Send any token**
Beyond PROS, agents can use this skill to send any ERC-20 token on the Pharos network.

**Check a balance**
Before making a payment, an agent can check whether a wallet has enough funds. This works for both native PROS and any ERC-20 token.

**Get token information**
An agent can look up the name and decimal precision of any token. This helps agents present payment amounts in a human-readable way.

**Estimate batch costs**
Before executing a batch payment, an agent can calculate exactly how much PROS is needed. This prevents failed transactions and helps agents plan ahead.

---

## How It Works

Every function in this contract is designed to be called by an AI agent as part of a larger workflow. Here is a simple example of what that looks like:

1. A user asks an agent to split a bill between three friends
2. The agent calls `estimateBatchTotal` to calculate the total amount needed
3. The agent calls `getNativeBalance` to confirm the user has enough funds
4. The agent calls `batchSendNative` with the three wallet addresses and their amounts
5. The contract sends the payments and emits an event confirming everything went through
6. The agent reads the event and reports back to the user that the payments are done

All of this happens on-chain, transparently, without any third party involved.

---

## Deployed Contract

| Network | Address |
|---|---|
| Pharos Testnet | `0x77C91303CDa1A54219cDeC6aa55d4691DDe09aEA` |

Verify on explorer: https://atlantic.pharosscan.xyz/address/0x77C91303CDa1A54219cDeC6aa55d4691DDe09aEA

---

## For Developers

### Requirements
- [Foundry](https://getfoundry.sh) installed
- A wallet funded with testnet PROS

### Clone and set up

### Run tests
forge test -v

### Deploy
cp .env.example .env
source .env && forge script script/Deploy.s.sol --rpc-url https://atlantic.dplabs-internal.com --broadcast

---

## Network Details

| | Testnet | Mainnet |
|---|---|---|
| Chain ID | 688689 | 1672 |
| RPC | https://atlantic.dplabs-internal.com | https://rpc.pharos.xyz |
| Explorer | https://atlantic.pharosscan.xyz | https://www.pharosscan.xyz |



## License

MIT# Pharos-Skill-Pay
