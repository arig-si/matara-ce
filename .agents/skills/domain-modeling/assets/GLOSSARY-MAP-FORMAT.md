# Glossary Map

## Contexts

- [Ordering](./src/ordering/GLOSSARY.md): receives and tracks *Customer* *Orders*
- [Billing](./src/billing/GLOSSARY.md): generates *Invoices* and processes payments
- [Fulfillment](./src/fulfillment/GLOSSARY.md): manages warehouse picking and shipping

## Relationships

- **Ordering → Fulfillment**: Ordering emits `OrderPlaced` events; Fulfillment consumes them to start picking
- **Fulfillment → Billing**: Fulfillment emits `ShipmentDispatched` events; Billing consumes them to generate *Invoices*
- **Ordering ↔ Billing**: Shared types for `CustomerId` and `Money`
