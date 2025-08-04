;; Parent Involvement Tracking Contract
;; Encourages and supports parent participation in school activities

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-PARENT-NOT-FOUND (err u501))
(define-constant ERR-INVALID-INPUT (err u502))
(define-constant ERR-ACTIVITY-NOT-FOUND (err u503))

;; Data Variables
(define-data-var current-school-year uint u2024)
(define-data-var min-volunteer-hours uint u1)
(define-data-var max-volunteer-hours uint u40)

;; Data Maps
(define-map parents
  { parent-id: uint }
  {
    name: (string-ascii 50),
    email: (string-ascii 50),
    phone: (string-ascii 15),
    children-ids: (list 5 uint),
    registration-date: uint
  }
)

(define-map parent-activities
  { parent-id: uint, activity-date: uint, activity-type: (string-ascii 30) }
  {
    hours-contributed: uint,
    description: (string-ascii 100),
    school-id: uint,
    verified-by: principal
  }
)

(define-map parent-totals
  { parent-id: uint, school-year: uint }
  {
    total-volunteer-hours: uint,
    total-activities: uint,
    conferences-attended: uint,
    events-participated: uint
  }
)

(define-map school-activities
  { school-id: uint, activity-id: uint }
  {
    activity-name: (string-ascii 50),
    activity-type: (string-ascii 30),
    date: uint,
    volunteer-hours-needed: uint,
    volunteer-hours-filled: uint,
    max-participants: uint,
    current-participants: uint
  }
)

(define-map activity-participants
  { school-id: uint, activity-id: uint, parent-id: uint }
  {
    signed-up-date: uint,
    hours-committed: uint,
    status: (string-ascii 20)
  }
)

(define-map school-coordinators
  { coordinator: principal }
  { school-id: uint }
)

(define-map next-activity-id
  { school-id: uint }
  { next-id: uint }
)

;; Authorization check
(define-private (is-school-coordinator (caller principal) (school-id uint))
  (match (map-get? school-coordinators { coordinator: caller })
    coord-data
    (is-eq (get school-id coord-data) school-id)
    false
  )
)

;; Get next activity ID for a school
(define-private (get-next-activity-id (school-id uint))
  (default-to u1 (get next-id (map-get? next-activity-id { school-id: school-id })))
)

;; Public Functions

;; Register parent
(define-public (register-parent
  (parent-id uint)
  (name (string-ascii 50))
  (email (string-ascii 50))
  (phone (string-ascii 15))
  (children-ids (list 5 uint))
)
  (begin
    (asserts! (> parent-id u0) ERR-INVALID-INPUT)
    (map-set parents
      { parent-id: parent-id }
      {
        name: name,
        email: email,
        phone: phone,
        children-ids: children-ids,
        registration-date: block-height
      }
    )
    (ok parent-id)
  )
)

;; Add school coordinator
(define-public (add-school-coordinator (coordinator principal) (school-id uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> school-id u0) ERR-INVALID-INPUT)
    (map-set school-coordinators { coordinator: coordinator } { school-id: school-id })
    (ok true)
  )
)

;; Create school activity
(define-public (create-school-activity
  (school-id uint)
  (activity-name (string-ascii 50))
  (activity-type (string-ascii 30))
  (date uint)
  (volunteer-hours-needed uint)
  (max-participants uint)
)
  (let ((activity-id (get-next-activity-id school-id)))
    (begin
      (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-school-coordinator tx-sender school-id)) ERR-NOT-AUTHORIZED)
      (asserts! (> volunteer-hours-needed u0) ERR-INVALID-INPUT)

      (map-set school-activities
        { school-id: school-id, activity-id: activity-id }
        {
          activity-name: activity-name,
          activity-type: activity-type,
          date: date,
          volunteer-hours-needed: volunteer-hours-needed,
          volunteer-hours-filled: u0,
          max-participants: max-participants,
          current-participants: u0
        }
      )

      ;; Update next activity ID
      (map-set next-activity-id
        { school-id: school-id }
        { next-id: (+ activity-id u1) }
      )

      (ok activity-id)
    )
  )
)

;; Sign up parent for activity
(define-public (signup-for-activity
  (parent-id uint)
  (school-id uint)
  (activity-id uint)
  (hours-committed uint)
)
  (match (map-get? school-activities { school-id: school-id, activity-id: activity-id })
    activity-data
    (begin
      (asserts! (is-some (map-get? parents { parent-id: parent-id })) ERR-PARENT-NOT-FOUND)
      (asserts! (< (get current-participants activity-data) (get max-participants activity-data)) ERR-INVALID-INPUT)
      (asserts! (and (>= hours-committed (var-get min-volunteer-hours)) (<= hours-committed (var-get max-volunteer-hours))) ERR-INVALID-INPUT)

      ;; Record signup
      (map-set activity-participants
        { school-id: school-id, activity-id: activity-id, parent-id: parent-id }
        {
          signed-up-date: block-height,
          hours-committed: hours-committed,
          status: "signed-up"
        }
      )

      ;; Update activity participant count
      (map-set school-activities
        { school-id: school-id, activity-id: activity-id }
        (merge activity-data {
          current-participants: (+ (get current-participants activity-data) u1)
        })
      )

      (ok true)
    )
    ERR-ACTIVITY-NOT-FOUND
  )
)

;; Log parent activity participation
(define-public (log-parent-activity
  (parent-id uint)
  (activity-type (string-ascii 30))
  (hours-contributed uint)
  (description (string-ascii 100))
  (school-id uint)
)
  (let (
    (activity-date block-height)
    (current-year (var-get current-school-year))
  )
    (begin
      (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-school-coordinator tx-sender school-id)) ERR-NOT-AUTHORIZED)
      (asserts! (is-some (map-get? parents { parent-id: parent-id })) ERR-PARENT-NOT-FOUND)
      (asserts! (and (>= hours-contributed (var-get min-volunteer-hours)) (<= hours-contributed (var-get max-volunteer-hours))) ERR-INVALID-INPUT)

      ;; Record activity
      (map-set parent-activities
        { parent-id: parent-id, activity-date: activity-date, activity-type: activity-type }
        {
          hours-contributed: hours-contributed,
          description: description,
          school-id: school-id,
          verified-by: tx-sender
        }
      )

      ;; Update parent totals
      (match (map-get? parent-totals { parent-id: parent-id, school-year: current-year })
        totals-data
        (let (
          (new-volunteer-hours (+ (get total-volunteer-hours totals-data) hours-contributed))
          (new-total-activities (+ (get total-activities totals-data) u1))
          (new-conferences (if (is-eq activity-type "conference") (+ (get conferences-attended totals-data) u1) (get conferences-attended totals-data)))
          (new-events (if (is-eq activity-type "event") (+ (get events-participated totals-data) u1) (get events-participated totals-data)))
        )
          (map-set parent-totals
            { parent-id: parent-id, school-year: current-year }
            {
              total-volunteer-hours: new-volunteer-hours,
              total-activities: new-total-activities,
              conferences-attended: new-conferences,
              events-participated: new-events
            }
          )
        )
        ;; First activity for this parent/year
        (map-set parent-totals
          { parent-id: parent-id, school-year: current-year }
          {
            total-volunteer-hours: hours-contributed,
            total-activities: u1,
            conferences-attended: (if (is-eq activity-type "conference") u1 u0),
            events-participated: (if (is-eq activity-type "event") u1 u0)
          }
        )
      )

      (ok activity-date)
    )
  )
)

;; Update activity participation status
(define-public (update-participation-status
  (parent-id uint)
  (school-id uint)
  (activity-id uint)
  (new-status (string-ascii 20))
)
  (match (map-get? activity-participants { school-id: school-id, activity-id: activity-id, parent-id: parent-id })
    participant-data
    (begin
      (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-school-coordinator tx-sender school-id)) ERR-NOT-AUTHORIZED)
      (map-set activity-participants
        { school-id: school-id, activity-id: activity-id, parent-id: parent-id }
        (merge participant-data { status: new-status })
      )
      (ok true)
    )
    ERR-INVALID-INPUT
  )
)

;; Read-only functions

;; Get parent information
(define-read-only (get-parent (parent-id uint))
  (map-get? parents { parent-id: parent-id })
)

;; Get parent activity
(define-read-only (get-parent-activity (parent-id uint) (activity-date uint) (activity-type (string-ascii 30)))
  (map-get? parent-activities { parent-id: parent-id, activity-date: activity-date, activity-type: activity-type })
)

;; Get parent totals for school year
(define-read-only (get-parent-totals (parent-id uint) (school-year uint))
  (map-get? parent-totals { parent-id: parent-id, school-year: school-year })
)

;; Get school activity
(define-read-only (get-school-activity (school-id uint) (activity-id uint))
  (map-get? school-activities { school-id: school-id, activity-id: activity-id })
)

;; Get activity participation
(define-read-only (get-activity-participation (school-id uint) (activity-id uint) (parent-id uint))
  (map-get? activity-participants { school-id: school-id, activity-id: activity-id, parent-id: parent-id })
)

;; Check if user is school coordinator
(define-read-only (is-coordinator (coordinator principal))
  (is-some (map-get? school-coordinators { coordinator: coordinator }))
)

;; Get volunteer hours range
(define-read-only (get-volunteer-hours-range)
  {
    min-hours: (var-get min-volunteer-hours),
    max-hours: (var-get max-volunteer-hours)
  }
)

;; Get current school year
(define-read-only (get-current-school-year)
  (var-get current-school-year)
)
