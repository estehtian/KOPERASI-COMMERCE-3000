# Operational workflows

## Product onboarding
Supplier proposes -> cooperative admin verifies -> SKU/unit/tax/category/price configured -> stock received -> product published -> availability monitored.

## Purchase & receiving
Purchase requisition -> approval -> purchase order -> supplier acknowledgement -> delivery -> goods receipt with quantity/quality/lot -> invoice matching -> payable approval -> payment -> inventory and accounting postings.

## Customer order
Cart -> server revalidates price and available stock -> reserve stock -> create pending payment -> payment provider callback verified -> confirm order -> pick/pack -> dispatch/pickup -> proof of delivery -> close order -> post sales journal.

## POS sale
Open cashier session -> scan/search item -> server checks price/stock -> accept cash or verified QRIS -> persist transaction idempotently -> stock movement + journal -> receipt -> close/reconcile cashier session.

## Returns/refunds
Request -> eligibility review -> receive/inspect goods -> inventory disposition (resell/quarantine/write-off) -> refund authorization -> payment provider confirmation -> reversal/adjustment journal -> audit record.

## Inventory rules
- Available = on_hand - reserved - quarantined.
- Negative stock disabled by default.
- Every change creates stock movement with source document and actor.
- Concurrent checkout uses row locking/atomic update and DB transaction.
- Stock counts create variance approvals; no silent overwrite.

## Multi-cooperative onboarding
Verify legal entity and authorized administrators -> create tenant -> verify unique code -> configure branches/warehouse/accounts -> invite users -> set roles -> import catalog only after template validation -> opening stock via approved opening-balance transaction -> training -> pilot acceptance -> activate commerce.

## Pilot roles
Cooperative admin, manager, cashier, warehouse operator, finance operator, supervisor/auditor, supplier, member/customer. Use least privilege and named accounts; no shared cashier login.
