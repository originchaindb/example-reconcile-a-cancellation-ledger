-- Reconcile a cancellation ledger
-- Run each statement separately in a fresh development database.

CREATE TABLE unishop.ledger (id TEXT PRIMARY KEY, booking TEXT, delta BIGINT);

INSERT INTO unishop.ledger VALUES ('A', 'Cabin1', 1), ('B', 'Cabin1', -1), ('C', 'Cabin2', 1), ('D', 'Cabin3', -1);

SELECT booking, SUM(delta) AS balance
FROM unishop.ledger
GROUP BY booking
ORDER BY booking;

SELECT booking
FROM unishop.ledger
GROUP BY booking HAVING SUM(delta) < 0;
