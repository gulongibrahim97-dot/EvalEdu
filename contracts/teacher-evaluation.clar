;; EvalEdu - Blockchain Teacher Evaluation System
;; A transparent and immutable teacher performance evaluation system

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-teacher-exists (err u102))
(define-constant err-teacher-not-found (err u103))
(define-constant err-invalid-score (err u104))
(define-constant err-evaluator-exists (err u105))
(define-constant err-evaluator-not-found (err u106))
(define-constant err-evaluation-not-found (err u107))
(define-constant err-invalid-input (err u108))

;; Maximum score value for validation
(define-constant max-score u100)

;; Data Variables
(define-data-var total-teachers uint u0)
(define-data-var total-evaluations uint u0)
(define-data-var system-initialized bool false)

;; Data Maps

;; Teacher profile storage
(define-map teachers
  principal
  {
    name: (string-ascii 100),
    department: (string-ascii 100),
    subject: (string-ascii 100),
    registration-time: uint,
    total-evaluations: uint,
    cumulative-score: uint,
    average-score: uint,
    active: bool
  }
)

;; Evaluation records storage
(define-map evaluations
  uint
  {
    evaluation-id: uint,
    teacher: principal,
    evaluator: principal,
    teaching-quality: uint,
    student-engagement: uint,
    course-material: uint,
    professionalism: uint,
    innovation: uint,
    overall-score: uint,
    comments: (string-utf8 500),
    academic-period: (string-ascii 50),
    timestamp: uint,
    verified: bool
  }
)

;; Teacher evaluation index - maps teacher to list of evaluation IDs
(define-map teacher-evaluation-index
  { teacher: principal, index: uint }
  uint
)

;; Authorized evaluators
(define-map evaluators
  principal
  {
    authorized: bool,
    added-by: principal,
    added-at: uint,
    total-evaluations-submitted: uint
  }
)

;; Evaluation statistics by academic period
(define-map period-statistics
  (string-ascii 50)
  {
    total-evaluations: uint,
    average-score: uint
  }
)

;; Private Functions

;; Calculate overall score from individual criteria
(define-private (calculate-overall-score
  (teaching uint)
  (engagement uint)
  (material uint)
  (professional uint)
  (innovation uint))
  (/ (+ teaching engagement material professional innovation) u5)
)

;; Validate score is within acceptable range
(define-private (is-valid-score (score uint))
  (and (>= score u0) (<= score max-score))
)

;; Check if all scores are valid
(define-private (validate-all-scores
  (teaching uint)
  (engagement uint)
  (material uint)
  (professional uint)
  (innovation uint))
  (and
    (is-valid-score teaching)
    (is-valid-score engagement)
    (is-valid-score material)
    (is-valid-score professional)
    (is-valid-score innovation)
  )
)

;; Update teacher's average score
(define-private (update-teacher-average (teacher principal) (new-score uint))
  (let
    (
      (teacher-data (unwrap! (map-get? teachers teacher) err-teacher-not-found))
      (current-total (get total-evaluations teacher-data))
      (current-cumulative (get cumulative-score teacher-data))
      (new-total (+ current-total u1))
      (new-cumulative (+ current-cumulative new-score))
      (new-average (/ new-cumulative new-total))
    )
    (ok (map-set teachers teacher
      (merge teacher-data {
        total-evaluations: new-total,
        cumulative-score: new-cumulative,
        average-score: new-average
      })
    ))
  )
)

;; Public Functions

;; Initialize the system (one-time setup)
(define-public (initialize-system)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (var-get system-initialized)) err-not-authorized)
    (var-set system-initialized true)
    (ok true)
  )
)

;; Register a new teacher in the system
(define-public (register-teacher
  (teacher principal)
  (name (string-ascii 100))
  (department (string-ascii 100))
  (subject (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? teachers teacher)) err-teacher-exists)
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> (len department) u0) err-invalid-input)
    (asserts! (> (len subject) u0) err-invalid-input)
    
    (map-set teachers teacher {
      name: name,
      department: department,
      subject: subject,
      registration-time: stacks-block-height,
      total-evaluations: u0,
      cumulative-score: u0,
      average-score: u0,
      active: true
    })
    
    (var-set total-teachers (+ (var-get total-teachers) u1))
    (ok true)
  )
)

;; Add an authorized evaluator
(define-public (add-evaluator (evaluator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? evaluators evaluator)) err-evaluator-exists)
    
    (map-set evaluators evaluator {
      authorized: true,
      added-by: tx-sender,
      added-at: stacks-block-height,
      total-evaluations-submitted: u0
    })
    
    (ok true)
  )
)

;; Remove an evaluator's authorization
(define-public (remove-evaluator (evaluator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? evaluators evaluator)) err-evaluator-not-found)
    
    (map-delete evaluators evaluator)
    (ok true)
  )
)

;; Submit a new evaluation for a teacher
(define-public (submit-evaluation
  (teacher principal)
  (teaching-quality uint)
  (student-engagement uint)
  (course-material uint)
  (professionalism uint)
  (innovation uint)
  (comments (string-utf8 500))
  (academic-period (string-ascii 50)))
  (let
    (
      (evaluator-data (unwrap! (map-get? evaluators tx-sender) err-not-authorized))
      (teacher-data (unwrap! (map-get? teachers teacher) err-teacher-not-found))
      (evaluation-id (var-get total-evaluations))
      (overall-score (calculate-overall-score teaching-quality student-engagement course-material professionalism innovation))
    )
    ;; Validate evaluator is authorized
    (asserts! (get authorized evaluator-data) err-not-authorized)
    
    ;; Validate teacher is active
    (asserts! (get active teacher-data) err-teacher-not-found)
    
    ;; Validate all scores
    (asserts! (validate-all-scores teaching-quality student-engagement course-material professionalism innovation) err-invalid-score)
    
    ;; Validate inputs
    (asserts! (> (len academic-period) u0) err-invalid-input)
    
    ;; Store evaluation
    (map-set evaluations evaluation-id {
      evaluation-id: evaluation-id,
      teacher: teacher,
      evaluator: tx-sender,
      teaching-quality: teaching-quality,
      student-engagement: student-engagement,
      course-material: course-material,
      professionalism: professionalism,
      innovation: innovation,
      overall-score: overall-score,
      comments: comments,
      academic-period: academic-period,
      timestamp: stacks-block-height,
      verified: true
    })
    
    ;; Add to teacher's evaluation index
    (map-set teacher-evaluation-index
      { teacher: teacher, index: (get total-evaluations teacher-data) }
      evaluation-id
    )
    
    ;; Update teacher's average score
    (try! (update-teacher-average teacher overall-score))
    
    ;; Update evaluator statistics
    (map-set evaluators tx-sender
      (merge evaluator-data {
        total-evaluations-submitted: (+ (get total-evaluations-submitted evaluator-data) u1)
      })
    )
    
    ;; Update global counter
    (var-set total-evaluations (+ evaluation-id u1))
    
    (ok evaluation-id)
  )
)

;; Deactivate a teacher (soft delete)
(define-public (deactivate-teacher (teacher principal))
  (let
    (
      (teacher-data (unwrap! (map-get? teachers teacher) err-teacher-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get active teacher-data) err-teacher-not-found)
    
    (map-set teachers teacher
      (merge teacher-data { active: false })
    )
    (ok true)
  )
)

;; Reactivate a teacher
(define-public (reactivate-teacher (teacher principal))
  (let
    (
      (teacher-data (unwrap! (map-get? teachers teacher) err-teacher-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (get active teacher-data)) err-teacher-exists)
    
    (map-set teachers teacher
      (merge teacher-data { active: true })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get teacher profile
(define-read-only (get-teacher-profile (teacher principal))
  (ok (unwrap! (map-get? teachers teacher) err-teacher-not-found))
)

;; Get specific evaluation details
(define-read-only (get-evaluation (evaluation-id uint))
  (ok (unwrap! (map-get? evaluations evaluation-id) err-evaluation-not-found))
)

;; Get evaluation ID for a teacher at specific index
(define-read-only (get-teacher-evaluation-id (teacher principal) (index uint))
  (ok (unwrap! (map-get? teacher-evaluation-index { teacher: teacher, index: index }) err-evaluation-not-found))
)

;; Get teacher's average score
(define-read-only (get-average-score (teacher principal))
  (let
    (
      (teacher-data (unwrap! (map-get? teachers teacher) err-teacher-not-found))
    )
    (ok (get average-score teacher-data))
  )
)

;; Get teacher's total evaluations count
(define-read-only (get-teacher-evaluation-count (teacher principal))
  (let
    (
      (teacher-data (unwrap! (map-get? teachers teacher) err-teacher-not-found))
    )
    (ok (get total-evaluations teacher-data))
  )
)

;; Check if address is an authorized evaluator
(define-read-only (is-evaluator (address principal))
  (match (map-get? evaluators address)
    evaluator-data (ok (get authorized evaluator-data))
    (ok false)
  )
)

;; Get evaluator details
(define-read-only (get-evaluator-info (evaluator principal))
  (ok (unwrap! (map-get? evaluators evaluator) err-evaluator-not-found))
)

;; Get total number of teachers
(define-read-only (get-total-teachers)
  (ok (var-get total-teachers))
)

;; Get total number of evaluations
(define-read-only (get-total-evaluations)
  (ok (var-get total-evaluations))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; Check if system is initialized
(define-read-only (is-system-initialized)
  (ok (var-get system-initialized))
)

;; Get teacher status (active or inactive)
(define-read-only (is-teacher-active (teacher principal))
  (match (map-get? teachers teacher)
    teacher-data (ok (get active teacher-data))
    err-teacher-not-found
  )
)

;; title: teacher-evaluation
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

