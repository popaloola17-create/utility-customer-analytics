(define-map consumption-patterns
  { pattern-id: uint }
  {
    customer: principal,
    month: uint,
    kwh-consumed: uint,
    peak-hour-usage: uint,
    consumption-trend: (string-ascii 20),
    recorded-date: uint
  }
)

(define-map demand-forecasts
  { forecast-id: uint }
  {
    region: (string-ascii 100),
    forecasted-kwh: uint,
    confidence-level: uint,
    forecast-method: (string-ascii 50),
    forecast-date: uint,
    validity-period: uint
  }
)

(define-map program-effectiveness
  { program-id: uint }
  {
    program-name: (string-ascii 100),
    enrolled-customers: uint,
    kwh-saved: uint,
    cost-savings: uint,
    effectiveness-score: uint,
    evaluation-date: uint
  }
)

(define-map personalization-data
  { profile-id: uint }
  {
    customer: principal,
    preferred-rate-plan: (string-ascii 50),
    energy-efficiency-score: uint,
    recommended-savings: uint,
    last-updated: uint,
    opt-in-status: bool
  }
)

(define-data-var pattern-counter uint u0)
(define-data-var forecast-counter uint u0)
(define-data-var program-counter uint u0)
(define-data-var profile-counter uint u0)
(define-data-var sequence-id uint u0)

(define-constant min-kwh u0)
(define-constant max-confidence u100)
(define-constant min-savings-threshold u10)

(define-public (record-consumption
  (customer principal)
  (month uint)
  (kwh-consumed uint)
  (peak-hour-usage uint)
)
  (let ((pattern-id (var-get pattern-counter)))
    (asserts! (>= kwh-consumed min-kwh) (err u101))
    (map-set consumption-patterns
      { pattern-id: pattern-id }
      {
        customer: customer,
        month: month,
        kwh-consumed: kwh-consumed,
        peak-hour-usage: peak-hour-usage,
        consumption-trend: "stable",
        recorded-date: (var-get sequence-id)
      }
    )
    (var-set pattern-counter (+ pattern-id u1))
    (var-set sequence-id (+ (var-get sequence-id) u1))
    (ok pattern-id)
  )
)

(define-public (create-demand-forecast
  (region (string-ascii 100))
  (forecasted-kwh uint)
  (confidence-level uint)
  (forecast-method (string-ascii 50))
  (validity-period uint)
)
  (let ((forecast-id (var-get forecast-counter)))
    (asserts! (<= confidence-level max-confidence) (err u201))
    (map-set demand-forecasts
      { forecast-id: forecast-id }
      {
        region: region,
        forecasted-kwh: forecasted-kwh,
        confidence-level: confidence-level,
        forecast-method: forecast-method,
        forecast-date: (var-get sequence-id),
        validity-period: validity-period
      }
    )
    (var-set forecast-counter (+ forecast-id u1))
    (var-set sequence-id (+ (var-get sequence-id) u1))
    (ok forecast-id)
  )
)

(define-public (evaluate-program-effectiveness
  (program-name (string-ascii 100))
  (enrolled-customers uint)
  (kwh-saved uint)
  (cost-savings uint)
)
  (let (
    (program-id (var-get program-counter))
    (score (if (> kwh-saved u0) (/ cost-savings kwh-saved) u0))
  )
    (asserts! (>= kwh-saved min-savings-threshold) (err u301))
    (map-set program-effectiveness
      { program-id: program-id }
      {
        program-name: program-name,
        enrolled-customers: enrolled-customers,
        kwh-saved: kwh-saved,
        cost-savings: cost-savings,
        effectiveness-score: score,
        evaluation-date: (var-get sequence-id)
      }
    )
    (var-set program-counter (+ program-id u1))
    (var-set sequence-id (+ (var-get sequence-id) u1))
    (ok program-id)
  )
)

(define-public (create-customer-profile
  (customer principal)
  (preferred-rate-plan (string-ascii 50))
  (energy-efficiency-score uint)
  (recommended-savings uint)
  (opt-in-status bool)
)
  (let ((profile-id (var-get profile-counter)))
    (asserts! (<= energy-efficiency-score u100) (err u401))
    (map-set personalization-data
      { profile-id: profile-id }
      {
        customer: customer,
        preferred-rate-plan: preferred-rate-plan,
        energy-efficiency-score: energy-efficiency-score,
        recommended-savings: recommended-savings,
        last-updated: (var-get sequence-id),
        opt-in-status: opt-in-status
      }
    )
    (var-set profile-counter (+ profile-id u1))
    (var-set sequence-id (+ (var-get sequence-id) u1))
    (ok profile-id)
  )
)

(define-read-only (get-consumption-pattern (pattern-id uint))
  (map-get? consumption-patterns { pattern-id: pattern-id })
)

(define-read-only (get-demand-forecast (forecast-id uint))
  (map-get? demand-forecasts { forecast-id: forecast-id })
)

(define-read-only (get-program-effectiveness (program-id uint))
  (map-get? program-effectiveness { program-id: program-id })
)

(define-read-only (get-customer-profile (profile-id uint))
  (map-get? personalization-data { profile-id: profile-id })
)

