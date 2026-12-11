/// Supabase project (publishable key is safe to ship in the client; data is protected by RLS).
const supabaseUrl = 'https://uhsdhkudjhllpaybyaoj.supabase.co';
const supabaseKey = 'sb_publishable_uUX4-4aKx1ciqLKYifyoEA_CTxnRMbP';

/// AI model results on the held-out test set (see ml/results/metrics.json)
const classifierAccuracy = 0.894;
const forecastMape = 12.8;

/// Demand forecaster validated on real Genpact data (ml/results/genpact/metrics.json)
const realDataWasteAvoided = 32.6;
