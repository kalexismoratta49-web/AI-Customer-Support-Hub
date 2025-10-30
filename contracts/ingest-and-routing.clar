;; ingest-and-routing.clar
;; Smart contract for ticket ingestion, intent classification, and SLA-based routing

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-ticket-closed (err u104))

;; Ticket status constants
(define-constant status-new u1)
(define-constant status-assigned u2)
(define-constant status-in-progress u3)
(define-constant status-resolved u4)
(define-constant status-closed u5)

;; Priority levels
(define-constant priority-low u1)
(define-constant priority-medium u2)
(define-constant priority-high u3)
(define-constant priority-urgent u4)

;; Data Variables
(define-data-var ticket-count uint u0)
(define-data-var agent-count uint u0)
(define-data-var classification-count uint u0)

;; Data Maps

;; Ticket storage
(define-map tickets
  { ticket-id: uint }
  {
    channel: (string-ascii 50),
    customer-id: (string-ascii 100),
    subject: (string-ascii 200),
    priority: uint,
    status: uint,
    assigned-agent: (optional principal),
    created-at: uint,
    updated-at: uint,
    created-by: principal
  }
)

;; Intent classification results
(define-map classifications
  { ticket-id: uint }
  {
    intent: (string-ascii 100),
    category: (string-ascii 50),
    confidence: uint,
    sentiment: (string-ascii 20),
    classified-at: uint
  }
)

;; Agent profiles
(define-map agents
  { agent: principal }
  {
    name: (string-ascii 100),
    skills: (list 5 (string-ascii 50)),
    tier: uint,
    active-tickets: uint,
    max-capacity: uint,
    online: bool
  }
)

;; SLA configurations
(define-map sla-targets
  { priority: uint }
  {
    response-time: uint,
    resolution-time: uint,
    escalation-threshold: uint
  }
)

;; Ticket routing history
(define-map routing-history
  { ticket-id: uint, sequence: uint }
  {
    from-agent: (optional principal),
    to-agent: principal,
    reason: (string-ascii 100),
    routed-at: uint
  }
)

;; Read-only functions

(define-read-only (get-ticket (ticket-id uint))
  (ok (map-get? tickets { ticket-id: ticket-id }))
)

(define-read-only (get-classification (ticket-id uint))
  (ok (map-get? classifications { ticket-id: ticket-id }))
)

(define-read-only (get-agent (agent principal))
  (ok (map-get? agents { agent: agent }))
)

(define-read-only (get-sla-target (priority uint))
  (ok (map-get? sla-targets { priority: priority }))
)

(define-read-only (get-routing-history (ticket-id uint) (sequence uint))
  (ok (map-get? routing-history { ticket-id: ticket-id, sequence: sequence }))
)

(define-read-only (get-ticket-count)
  (ok (var-get ticket-count))
)

(define-read-only (get-agent-count)
  (ok (var-get agent-count))
)

;; Public functions

;; Create a new support ticket
(define-public (create-ticket
  (channel (string-ascii 50))
  (customer-id (string-ascii 100))
  (subject (string-ascii 200))
  (priority-level (string-ascii 20))
  (timestamp uint))
  (let
    (
      (new-ticket-id (+ (var-get ticket-count) u1))
      (priority (if (is-eq priority-level "urgent") priority-urgent
                    (if (is-eq priority-level "high") priority-high
                        (if (is-eq priority-level "medium") priority-medium
                            priority-low))))
    )
    (map-set tickets
      { ticket-id: new-ticket-id }
      {
        channel: channel,
        customer-id: customer-id,
        subject: subject,
        priority: priority,
        status: status-new,
        assigned-agent: none,
        created-at: timestamp,
        updated-at: timestamp,
        created-by: tx-sender
      }
    )
    (var-set ticket-count new-ticket-id)
    (ok new-ticket-id)
  )
)

;; Classify ticket intent using LLM results
(define-public (classify-intent
  (ticket-id uint)
  (intent (string-ascii 100))
  (category (string-ascii 50))
  (confidence uint)
  (sentiment (string-ascii 20))
  (timestamp uint))
  (begin
    (asserts! (is-some (map-get? tickets { ticket-id: ticket-id })) err-not-found)
    (asserts! (and (>= confidence u0) (<= confidence u100)) err-invalid-input)
    (map-set classifications
      { ticket-id: ticket-id }
      {
        intent: intent,
        category: category,
        confidence: confidence,
        sentiment: sentiment,
        classified-at: timestamp
      }
    )
    (var-set classification-count (+ (var-get classification-count) u1))
    (ok true)
  )
)

;; Register an agent
(define-public (register-agent
  (name (string-ascii 100))
  (skills (list 5 (string-ascii 50)))
  (tier uint)
  (max-capacity uint))
  (begin
    (map-set agents
      { agent: tx-sender }
      {
        name: name,
        skills: skills,
        tier: tier,
        active-tickets: u0,
        max-capacity: max-capacity,
        online: true
      }
    )
    (var-set agent-count (+ (var-get agent-count) u1))
    (ok true)
  )
)

;; Update agent status
(define-public (update-agent-status (online bool))
  (let
    (
      (agent-data (unwrap! (map-get? agents { agent: tx-sender }) err-not-found))
    )
    (map-set agents
      { agent: tx-sender }
      (merge agent-data { online: online })
    )
    (ok true)
  )
)

;; Route ticket to agent
(define-public (route-ticket
  (ticket-id uint)
  (agent principal)
  (reason (string-ascii 100))
  (timestamp uint))
  (let
    (
      (ticket (unwrap! (map-get? tickets { ticket-id: ticket-id }) err-not-found))
      (agent-data (unwrap! (map-get? agents { agent: agent }) err-not-found))
      (current-capacity (get active-tickets agent-data))
    )
    (asserts! (not (is-eq (get status ticket) status-closed)) err-ticket-closed)
    (asserts! (< current-capacity (get max-capacity agent-data)) err-invalid-input)
    (asserts! (get online agent-data) err-invalid-input)
    
    ;; Update ticket
    (map-set tickets
      { ticket-id: ticket-id }
      (merge ticket {
        assigned-agent: (some agent),
        status: status-assigned,
        updated-at: timestamp
      })
    )
    
    ;; Update agent capacity
    (map-set agents
      { agent: agent }
      (merge agent-data {
        active-tickets: (+ current-capacity u1)
      })
    )
    
    ;; Record routing history
    (map-set routing-history
      { ticket-id: ticket-id, sequence: u1 }
      {
        from-agent: (get assigned-agent ticket),
        to-agent: agent,
        reason: reason,
        routed-at: timestamp
      }
    )
    
    (ok true)
  )
)

;; Update ticket status
(define-public (update-ticket-status
  (ticket-id uint)
  (new-status uint)
  (timestamp uint))
  (let
    (
      (ticket (unwrap! (map-get? tickets { ticket-id: ticket-id }) err-not-found))
      (assigned (get assigned-agent ticket))
    )
    (asserts! (is-some assigned) err-unauthorized)
    (asserts! (is-eq (some tx-sender) assigned) err-unauthorized)
    (asserts! (and (>= new-status status-new) (<= new-status status-closed)) err-invalid-input)
    
    (map-set tickets
      { ticket-id: ticket-id }
      (merge ticket {
        status: new-status,
        updated-at: timestamp
      })
    )
    
    ;; If closing ticket, decrease agent capacity
    (if (is-eq new-status status-closed)
      (let
        (
          (agent-data (unwrap! (map-get? agents { agent: tx-sender }) err-not-found))
        )
        (map-set agents
          { agent: tx-sender }
          (merge agent-data {
            active-tickets: (if (> (get active-tickets agent-data) u0)
                                (- (get active-tickets agent-data) u1)
                                u0)
          })
        )
        (ok true)
      )
      (ok true)
    )
  )
)

;; Set SLA targets (admin only)
(define-public (set-sla-target
  (priority uint)
  (response-time uint)
  (resolution-time uint)
  (escalation-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (>= priority priority-low) (<= priority priority-urgent)) err-invalid-input)
    (map-set sla-targets
      { priority: priority }
      {
        response-time: response-time,
        resolution-time: resolution-time,
        escalation-threshold: escalation-threshold
      }
    )
    (ok true)
  )
)

;; Calculate if ticket is overdue based on SLA
(define-read-only (is-ticket-overdue (ticket-id uint) (current-time uint))
  (let
    (
      (ticket (unwrap! (map-get? tickets { ticket-id: ticket-id }) err-not-found))
      (sla (unwrap! (map-get? sla-targets { priority: (get priority ticket) }) err-not-found))
      (elapsed (- current-time (get created-at ticket)))
    )
    (if (is-eq (get status ticket) status-resolved)
      (ok (> elapsed (get resolution-time sla)))
      (ok (> elapsed (get response-time sla)))
    )
  )
)

;; Get agent workload
(define-read-only (get-agent-workload (agent principal))
  (let
    (
      (agent-data (unwrap! (map-get? agents { agent: agent }) err-not-found))
    )
    (ok {
      active: (get active-tickets agent-data),
      capacity: (get max-capacity agent-data),
      utilization: (/ (* (get active-tickets agent-data) u100) (get max-capacity agent-data))
    })
  )
)

;; title: ingest-and-routing
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

