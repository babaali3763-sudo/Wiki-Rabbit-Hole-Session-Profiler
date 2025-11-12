;; title: tab-ancestry-tree-constructor
;; version: 1.0.0
;; summary: Builds genealogy of how you got from taxes to medieval warfare
;; description: This contract manages the tree structure of browsing sessions,
;;              tracking topic relationships and building a complete ancestry
;;              of research paths taken during wiki rabbit hole sessions.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-depth (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-parent (err u105))
(define-constant err-session-closed (err u106))
(define-constant max-topic-length u256)
(define-constant max-depth u100)

;; Data Variables
(define-data-var session-counter uint u0)
(define-data-var topic-node-counter uint u0)

;; Data Maps

;; Session tracking: maps session-id to session details
(define-map sessions
  { session-id: uint }
  {
    owner: principal,
    start-time: uint,
    original-topic: (string-ascii 256),
    status: (string-ascii 10),
    total-nodes: uint,
    max-depth-reached: uint
  }
)

;; Topic nodes: maps node-id to topic details
(define-map topic-nodes
  { node-id: uint }
  {
    session-id: uint,
    topic-name: (string-ascii 256),
    timestamp: uint,
    parent-node-id: (optional uint),
    depth: uint,
    visit-duration: uint,
    child-count: uint
  }
)

;; Session root nodes: maps session-id to root node-id
(define-map session-roots
  { session-id: uint }
  { root-node-id: uint }
)

;; Topic relationships: maps parent-child relationships
(define-map topic-relationships
  { parent-id: uint, child-id: uint }
  { branching-point: bool }
)

;; User sessions: tracks all session IDs for a user
(define-map user-sessions
  { user: principal, session-index: uint }
  { session-id: uint }
)

(define-map user-session-count
  { user: principal }
  { count: uint }
)

;; Public Functions

;; Create a new browsing session
(define-public (create-session (original-topic (string-ascii 256)))
  (let
    (
      (session-id (+ (var-get session-counter) u1))
      (user-count (default-to u0 (get count (map-get? user-session-count { user: tx-sender }))))
    )
    (asserts! (> (len original-topic) u0) err-not-found)
    (asserts! (<= (len original-topic) max-topic-length) err-invalid-depth)
    
    ;; Create session
    (map-set sessions
      { session-id: session-id }
      {
        owner: tx-sender,
        start-time: stacks-block-height,
        original-topic: original-topic,
        status: "active",
        total-nodes: u0,
        max-depth-reached: u0
      }
    )
    
    ;; Track user sessions
    (map-set user-sessions
      { user: tx-sender, session-index: user-count }
      { session-id: session-id }
    )
    
    (map-set user-session-count
      { user: tx-sender }
      { count: (+ user-count u1) }
    )
    
    (var-set session-counter session-id)
    (ok session-id)
  )
)

;; Add a topic node to the session tree
(define-public (add-topic-node 
    (session-id uint) 
    (topic-name (string-ascii 256)) 
    (parent-node-id (optional uint))
    (visit-duration uint)
  )
  (let
    (
      (node-id (+ (var-get topic-node-counter) u1))
      (session-data (unwrap! (map-get? sessions { session-id: session-id }) err-not-found))
      (depth (if (is-none parent-node-id)
                 u0
                 (+ u1 (get depth (unwrap! (map-get? topic-nodes { node-id: (unwrap-panic parent-node-id) }) err-invalid-parent)))))
    )
    ;; Verify session ownership and status
    (asserts! (is-eq (get owner session-data) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status session-data) "active") err-session-closed)
    (asserts! (> (len topic-name) u0) err-not-found)
    (asserts! (<= depth max-depth) err-invalid-depth)
    
    ;; Verify parent exists if provided
    (if (is-some parent-node-id)
      (begin
        (asserts! (is-some (map-get? topic-nodes { node-id: (unwrap-panic parent-node-id) })) err-invalid-parent)
        ;; Update parent's child count
        (let ((parent-data (unwrap-panic (map-get? topic-nodes { node-id: (unwrap-panic parent-node-id) }))))
          (map-set topic-nodes
            { node-id: (unwrap-panic parent-node-id) }
            (merge parent-data { child-count: (+ (get child-count parent-data) u1) })
          )
        )
      )
      true
    )
    
    ;; Create topic node
    (map-set topic-nodes
      { node-id: node-id }
      {
        session-id: session-id,
        topic-name: topic-name,
        timestamp: stacks-block-height,
        parent-node-id: parent-node-id,
        depth: depth,
        visit-duration: visit-duration,
        child-count: u0
      }
    )
    
    ;; If this is the root node, set it
    (if (is-none parent-node-id)
      (map-set session-roots { session-id: session-id } { root-node-id: node-id })
      true
    )
    
    ;; Update session stats
    (map-set sessions
      { session-id: session-id }
      (merge session-data {
        total-nodes: (+ (get total-nodes session-data) u1),
        max-depth-reached: (if (> depth (get max-depth-reached session-data)) depth (get max-depth-reached session-data))
      })
    )
    
    (var-set topic-node-counter node-id)
    (ok node-id)
  )
)

;; Link two topics as parent-child relationship
(define-public (link-topics (parent-id uint) (child-id uint) (is-branching bool))
  (let
    (
      (parent-node (unwrap! (map-get? topic-nodes { node-id: parent-id }) err-not-found))
      (child-node (unwrap! (map-get? topic-nodes { node-id: child-id }) err-not-found))
      (session-data (unwrap! (map-get? sessions { session-id: (get session-id parent-node) }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq (get owner session-data) tx-sender) err-unauthorized)
    (asserts! (is-eq (get session-id parent-node) (get session-id child-node)) err-not-found)
    
    ;; Create relationship
    (map-set topic-relationships
      { parent-id: parent-id, child-id: child-id }
      { branching-point: is-branching }
    )
    (ok true)
  )
)

;; Close a session
(define-public (close-session (session-id uint))
  (let
    (
      (session-data (unwrap! (map-get? sessions { session-id: session-id }) err-not-found))
    )
    (asserts! (is-eq (get owner session-data) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status session-data) "active") err-session-closed)
    
    (map-set sessions
      { session-id: session-id }
      (merge session-data { status: "closed" })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get session details
(define-read-only (get-session (session-id uint))
  (ok (map-get? sessions { session-id: session-id }))
)

;; Get topic node details
(define-read-only (get-topic-node (node-id uint))
  (ok (map-get? topic-nodes { node-id: node-id }))
)

;; Get session root node
(define-read-only (get-session-root (session-id uint))
  (ok (map-get? session-roots { session-id: session-id }))
)

;; Get topic relationship
(define-read-only (get-relationship (parent-id uint) (child-id uint))
  (ok (map-get? topic-relationships { parent-id: parent-id, child-id: child-id }))
)

;; Calculate the depth of a specific node
(define-read-only (calculate-depth (node-id uint))
  (ok (get depth (unwrap! (map-get? topic-nodes { node-id: node-id }) err-not-found)))
)

;; Get user session count
(define-read-only (get-user-session-count (user principal))
  (ok (default-to u0 (get count (map-get? user-session-count { user: user }))))
)

;; Get user session by index
(define-read-only (get-user-session (user principal) (session-index uint))
  (ok (map-get? user-sessions { user: user, session-index: session-index }))
)

;; Get current session counter
(define-read-only (get-session-counter)
  (ok (var-get session-counter))
)

;; Get current topic node counter
(define-read-only (get-node-counter)
  (ok (var-get topic-node-counter))
)

