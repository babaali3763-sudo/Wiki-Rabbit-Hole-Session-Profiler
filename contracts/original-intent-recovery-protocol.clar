;; title: original-intent-recovery-protocol
;; version: 1.0.0
;; summary: Attempts to remember what you were actually researching
;; description: This contract handles intent tracking and recovery mechanisms,
;;              helping users navigate back to their original research goal
;;              by providing breadcrumb trails and deviation analysis.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-invalid-input (err u204))
(define-constant err-intent-closed (err u205))
(define-constant max-query-length u256)
(define-constant max-category-length u64)
(define-constant max-breadcrumb-trail u50)
(define-constant high-priority u3)
(define-constant medium-priority u2)
(define-constant low-priority u1)

;; Data Variables
(define-data-var intent-counter uint u0)
(define-data-var breadcrumb-counter uint u0)

;; Data Maps

;; Intent records: stores original research goals
(define-map intent-records
  { intent-id: uint }
  {
    owner: principal,
    original-query: (string-ascii 256),
    category: (string-ascii 64),
    priority: uint,
    created-at: uint,
    status: (string-ascii 10),
    total-topics-visited: uint
  }
)

;; Current focus tracking: what user is currently looking at
(define-map current-focus
  { intent-id: uint }
  {
    current-topic: (string-ascii 256),
    last-updated: uint,
    focus-changes: uint
  }
)

;; Deviation metrics: measures drift from original intent
(define-map deviation-metrics
  { intent-id: uint }
  {
    time-elapsed: uint,
    topic-count: uint,
    deviation-score: uint,
    furthest-deviation: uint
  }
)

;; Breadcrumb trail: path back to original intent
(define-map breadcrumb-trails
  { breadcrumb-id: uint }
  {
    intent-id: uint,
    topic: (string-ascii 256),
    position: uint,
    timestamp: uint
  }
)

;; Intent breadcrumb index: maps intent to breadcrumb count
(define-map intent-breadcrumb-index
  { intent-id: uint }
  { breadcrumb-count: uint }
)

;; User intents: tracks all intent IDs for a user
(define-map user-intents
  { user: principal, intent-index: uint }
  { intent-id: uint }
)

(define-map user-intent-count
  { user: principal }
  { count: uint }
)

;; Refocus suggestions: recommendations to return to goal
(define-map refocus-suggestions
  { intent-id: uint }
  {
    suggestion: (string-ascii 256),
    relevance-score: uint,
    generated-at: uint
  }
)

;; Public Functions

;; Record a new original intent
(define-public (record-intent 
    (original-query (string-ascii 256))
    (category (string-ascii 64))
    (priority uint)
  )
  (let
    (
      (intent-id (+ (var-get intent-counter) u1))
      (user-count (default-to u0 (get count (map-get? user-intent-count { user: tx-sender }))))
    )
    (asserts! (> (len original-query) u0) err-invalid-input)
    (asserts! (<= (len original-query) max-query-length) err-invalid-input)
    (asserts! (> (len category) u0) err-invalid-input)
    (asserts! (<= (len category) max-category-length) err-invalid-input)
    (asserts! (and (>= priority low-priority) (<= priority high-priority)) err-invalid-input)
    
    ;; Create intent record
    (map-set intent-records
      { intent-id: intent-id }
      {
        owner: tx-sender,
        original-query: original-query,
        category: category,
        priority: priority,
        created-at: stacks-block-height,
        status: "active",
        total-topics-visited: u0
      }
    )
    
    ;; Initialize current focus
    (map-set current-focus
      { intent-id: intent-id }
      {
        current-topic: original-query,
        last-updated: stacks-block-height,
        focus-changes: u0
      }
    )
    
    ;; Initialize deviation metrics
    (map-set deviation-metrics
      { intent-id: intent-id }
      {
        time-elapsed: u0,
        topic-count: u0,
        deviation-score: u0,
        furthest-deviation: u0
      }
    )
    
    ;; Initialize breadcrumb index
    (map-set intent-breadcrumb-index
      { intent-id: intent-id }
      { breadcrumb-count: u0 }
    )
    
    ;; Track user intents
    (map-set user-intents
      { user: tx-sender, intent-index: user-count }
      { intent-id: intent-id }
    )
    
    (map-set user-intent-count
      { user: tx-sender }
      { count: (+ user-count u1) }
    )
    
    (var-set intent-counter intent-id)
    (ok intent-id)
  )
)

;; Update current topic being viewed
(define-public (update-current-topic (intent-id uint) (new-topic (string-ascii 256)))
  (let
    (
      (intent-data (unwrap! (map-get? intent-records { intent-id: intent-id }) err-not-found))
      (focus-data (unwrap! (map-get? current-focus { intent-id: intent-id }) err-not-found))
      (breadcrumb-index (unwrap! (map-get? intent-breadcrumb-index { intent-id: intent-id }) err-not-found))
      (breadcrumb-id (+ (var-get breadcrumb-counter) u1))
    )
    (asserts! (is-eq (get owner intent-data) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status intent-data) "active") err-intent-closed)
    (asserts! (> (len new-topic) u0) err-invalid-input)
    
    ;; Update current focus
    (map-set current-focus
      { intent-id: intent-id }
      {
        current-topic: new-topic,
        last-updated: stacks-block-height,
        focus-changes: (+ (get focus-changes focus-data) u1)
      }
    )
    
    ;; Add breadcrumb if under limit
    (if (< (get breadcrumb-count breadcrumb-index) max-breadcrumb-trail)
      (begin
        (map-set breadcrumb-trails
          { breadcrumb-id: breadcrumb-id }
          {
            intent-id: intent-id,
            topic: new-topic,
            position: (get breadcrumb-count breadcrumb-index),
            timestamp: stacks-block-height
          }
        )
        (map-set intent-breadcrumb-index
          { intent-id: intent-id }
          { breadcrumb-count: (+ (get breadcrumb-count breadcrumb-index) u1) }
        )
        (var-set breadcrumb-counter breadcrumb-id)
      )
      true
    )
    
    ;; Update intent record
    (map-set intent-records
      { intent-id: intent-id }
      (merge intent-data { total-topics-visited: (+ (get total-topics-visited intent-data) u1) })
    )
    
    (ok true)
  )
)

;; Calculate deviation from original intent
(define-public (calculate-deviation (intent-id uint) (deviation-score uint))
  (let
    (
      (intent-data (unwrap! (map-get? intent-records { intent-id: intent-id }) err-not-found))
      (metrics (unwrap! (map-get? deviation-metrics { intent-id: intent-id }) err-not-found))
      (time-diff (- stacks-block-height (get created-at intent-data)))
    )
    (asserts! (is-eq (get owner intent-data) tx-sender) err-unauthorized)
    
    ;; Update deviation metrics
    (map-set deviation-metrics
      { intent-id: intent-id }
      {
        time-elapsed: time-diff,
        topic-count: (get total-topics-visited intent-data),
        deviation-score: deviation-score,
        furthest-deviation: (if (> deviation-score (get furthest-deviation metrics))
                                deviation-score
                                (get furthest-deviation metrics))
      }
    )
    
    (ok deviation-score)
  )
)

;; Generate refocus suggestion
(define-public (suggest-refocus (intent-id uint) (suggestion (string-ascii 256)) (relevance uint))
  (let
    (
      (intent-data (unwrap! (map-get? intent-records { intent-id: intent-id }) err-not-found))
    )
    (asserts! (is-eq (get owner intent-data) tx-sender) err-unauthorized)
    (asserts! (> (len suggestion) u0) err-invalid-input)
    (asserts! (> relevance u0) err-invalid-input)
    
    (map-set refocus-suggestions
      { intent-id: intent-id }
      {
        suggestion: suggestion,
        relevance-score: relevance,
        generated-at: stacks-block-height
      }
    )
    
    (ok true)
  )
)

;; Close an intent tracking session
(define-public (close-intent (intent-id uint))
  (let
    (
      (intent-data (unwrap! (map-get? intent-records { intent-id: intent-id }) err-not-found))
    )
    (asserts! (is-eq (get owner intent-data) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status intent-data) "active") err-intent-closed)
    
    (map-set intent-records
      { intent-id: intent-id }
      (merge intent-data { status: "closed" })
    )
    
    (ok true)
  )
)

;; Read-Only Functions

;; Get intent record
(define-read-only (get-intent (intent-id uint))
  (ok (map-get? intent-records { intent-id: intent-id }))
)

;; Get current focus
(define-read-only (get-current-focus (intent-id uint))
  (ok (map-get? current-focus { intent-id: intent-id }))
)

;; Get deviation metrics
(define-read-only (get-deviation-metrics (intent-id uint))
  (ok (map-get? deviation-metrics { intent-id: intent-id }))
)

;; Get breadcrumb by ID
(define-read-only (get-breadcrumb (breadcrumb-id uint))
  (ok (map-get? breadcrumb-trails { breadcrumb-id: breadcrumb-id }))
)

;; Get breadcrumb count for intent
(define-read-only (get-breadcrumb-count (intent-id uint))
  (ok (get breadcrumb-count (unwrap! (map-get? intent-breadcrumb-index { intent-id: intent-id }) err-not-found)))
)

;; Get refocus suggestion
(define-read-only (get-refocus-suggestion (intent-id uint))
  (ok (map-get? refocus-suggestions { intent-id: intent-id }))
)

;; Get user intent count
(define-read-only (get-user-intent-count (user principal))
  (ok (default-to u0 (get count (map-get? user-intent-count { user: user }))))
)

;; Get user intent by index
(define-read-only (get-user-intent (user principal) (intent-index uint))
  (ok (map-get? user-intents { user: user, intent-index: intent-index }))
)

;; Get current intent counter
(define-read-only (get-intent-counter)
  (ok (var-get intent-counter))
)

;; Get current breadcrumb counter
(define-read-only (get-breadcrumb-counter)
  (ok (var-get breadcrumb-counter))
)

;; Calculate if user should refocus (based on deviation score)
(define-read-only (should-refocus (intent-id uint) (threshold uint))
  (let
    (
      (metrics (unwrap! (map-get? deviation-metrics { intent-id: intent-id }) err-not-found))
    )
    (ok (>= (get deviation-score metrics) threshold))
  )
)

