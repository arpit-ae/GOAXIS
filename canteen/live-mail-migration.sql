-- Apply once to fresh databases after payment-schema.sql. Columns already applied on production.
ALTER TABLE canteen_payments ADD COLUMN gateway_status TEXT NOT NULL DEFAULT 'UNKNOWN';
ALTER TABLE events ADD COLUMN attempts INTEGER NOT NULL DEFAULT 0;
ALTER TABLE events ADD COLUMN last_attempt INTEGER NOT NULL DEFAULT 0;
CREATE TRIGGER IF NOT EXISTS gc_live_order_email AFTER INSERT ON orders WHEN NEW.scope='live' BEGIN
INSERT OR IGNORE INTO events(id,recipient,subject,message,created) VALUES('paid-'||NEW.id||'-student',NEW.owner,'Payment successful • GC-'||printf('%05d',NEW.id),'Your payment of Rs '||printf('%.2f',NEW.total/100.0)||' is verified. Track https://goaxis.in/canteen/orders',NEW.created);
INSERT OR IGNORE INTO events(id,recipient,subject,message,created) VALUES('received-'||NEW.id||'-student',NEW.owner,'Order received • GC-'||printf('%05d',NEW.id),'Your order has been received by the canteen. Digital token GC-'||printf('%05d',NEW.id)||'. Track https://goaxis.in/canteen/orders',NEW.created);
END;
CREATE TRIGGER IF NOT EXISTS gc_live_status_email AFTER UPDATE OF status ON orders WHEN NEW.scope='live' AND NEW.status<>OLD.status BEGIN
INSERT OR IGNORE INTO events(id,recipient,subject,message,created) VALUES('status-'||NEW.id||'-'||NEW.status,NEW.owner,'Order GC-'||printf('%05d',NEW.id)||' • '||NEW.status,'Your canteen order GC-'||printf('%05d',NEW.id)||' is '||NEW.status||'. '||CASE WHEN NEW.status='Ready' THEN 'Collect it from the counter. ' ELSE '' END||'Track https://goaxis.in/canteen/orders',NEW.updated);
END;