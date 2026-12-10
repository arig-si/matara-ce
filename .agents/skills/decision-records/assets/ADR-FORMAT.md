---
status: accepted
title: Publish Order Events through an Outbox
summary: Order Events are written to the Outbox in the same transaction as the Order, and a relay publishes them to the bus.
---

# Publish *Order Events* through an *Outbox*

Billing and Fulfillment act on *Order Events*, and publishing to the bus from the request can lose an *Order Event* or send one for an *Order* that was rolled back. We write each *Order Event* to the *Outbox* in the *Order*'s own transaction, and a relay publishes it and marks it sent. Consumers MUST tolerate duplicates, because the relay can publish an *Order Event* twice.
