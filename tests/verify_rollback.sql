\set ON_ERROR_STOP on
DO $test$
BEGIN
  IF to_regclass('cicd_demo.orders_customer_created_idx') IS NOT NULL THEN
    RAISE EXCEPTION 'Index rollback did not remove index';
  END IF;
  IF (SELECT count(*) FROM public.databasechangelog WHERE author='portfolio-lab') <> 2 THEN
    RAISE EXCEPTION 'Unexpected changelog after rollback';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM cicd_demo.orders WHERE order_id=10001 AND status='OPEN') THEN
    RAISE EXCEPTION 'Rollback changed expected data';
  END IF;
END;
$test$;
