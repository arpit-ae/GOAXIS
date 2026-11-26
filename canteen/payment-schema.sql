CREATE TABLE IF NOT EXISTS canteen_payments (request_id TEXT PRIMARY KEY, owner TEXT NOT NULL, items TEXT NOT NULL, total INTEGER NOT NULL CHECK(total>0), checkout TEXT NOT NULL, gateway_id TEXT UNIQUE, receipt_token TEXT, payment_session TEXT, environment TEXT, state TEXT NOT NULL DEFAULT 'pending', order_id INTEGER UNIQUE, created INTEGER NOT NULL, checked INTEGER NOT NULL DEFAULT 0);
CREATE INDEX IF NOT EXISTS canteen_payments_owner ON canteen_payments(owner,state);
CREATE INDEX IF NOT EXISTS canteen_payments_state ON canteen_payments(state,checked);
