\set ON_ERROR_STOP on
INSERT INTO cicd_demo.orders(order_id,customer_id,amount)
VALUES (10001,42,15.50) ON CONFLICT (order_id) DO NOTHING;
DO $test$
BEGIN
  IF (SELECT count(*) FROM public.databasechangelog WHERE author='portfolio-lab') <> 3 THEN
    RAISE EXCEPTION 'Unexpected changelog entry count';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM cicd_demo.orders WHERE order_id=10001 AND amount=15.50 AND status='OPEN') THEN
    RAISE EXCEPTION 'Synthetic row failed';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_index WHERE indexrelid=to_regclass('cicd_demo.orders_customer_created_idx') AND indisvalid) THEN
    RAISE EXCEPTION 'Missing or invalid index';
  END IF;
END;
$test$;
