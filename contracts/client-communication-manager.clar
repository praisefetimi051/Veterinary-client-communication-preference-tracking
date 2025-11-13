;; Veterinary Client Communication Preference Tracking
;; A smart contract for managing client communication preferences, automating reminders, and optimizing engagement

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-inactive (err u105))

;; Communication channel types
(define-constant channel-email u1)
(define-constant channel-sms u2)
(define-constant channel-phone u3)
(define-constant channel-mail u4)

;; Communication types
(define-constant type-reminder u1)
(define-constant type-health-update u2)
(define-constant type-general u3)

;; Communication status
(define-constant status-scheduled u1)
(define-constant status-sent u2)
(define-constant status-delivered u3)
(define-constant status-read u4)
(define-constant status-responded u5)
(define-constant status-failed u6)

;; Data Variables
(define-data-var client-id-nonce uint u0)
(define-data-var communication-id-nonce uint u0)
(define-data-var reminder-id-nonce uint u0)
(define-data-var practice-name (string-ascii 100) "")
(define-data-var default-reminder-hours uint u24)

;; Data Maps

;; Client profiles with communication preferences
(define-map clients
    { client-id: uint }
    {
        owner: principal,
        name: (string-utf8 100),
        email: (string-ascii 100),
        phone: (string-ascii 20),
        preferred-channel: uint,
        opt-in-reminders: bool,
        opt-in-health-updates: bool,
        opt-in-general: bool,
        language: (string-ascii 10),
        engagement-score: uint,
        total-communications: uint,
        total-responses: uint,
        created-at: uint,
        active: bool
    }
)

;; Client lookup by principal
(define-map client-principals
    { owner: principal }
    { client-id: uint }
)

;; Communication records
(define-map communications
    { communication-id: uint }
    {
        client-id: uint,
        comm-type: uint,
        channel: uint,
        subject: (string-utf8 200),
        status: uint,
        sent-at: uint,
        delivered-at: uint,
        responded-at: uint,
        pet-id: uint,
        created-by: principal
    }
)

;; Reminder schedules
(define-map reminders
    { reminder-id: uint }
    {
        client-id: uint,
        pet-id: uint,
        reminder-type: (string-ascii 50),
        channel: uint,
        schedule-hours: uint,
        next-due: uint,
        recurring: bool,
        active: bool,
        created-at: uint
    }
)

;; Pet information for reminders
(define-map pets
    { pet-id: uint }
    {
        client-id: uint,
        name: (string-utf8 50),
        species: (string-ascii 20),
        breed: (string-utf8 50),
        birth-date: uint,
        active: bool
    }
)

;; Practice settings
(define-map practice-settings
    { setting-key: (string-ascii 50) }
    { setting-value: (string-ascii 200) }
)

;; Authorization for staff members
(define-map authorized-staff
    { staff: principal }
    { authorized: bool, role: (string-ascii 20) }
)

;; Private Functions

(define-private (is-authorized (caller principal))
    (or 
        (is-eq caller contract-owner)
        (default-to false (get authorized (map-get? authorized-staff { staff: caller })))
    )
)

(define-private (calculate-engagement (total-comms uint) (total-responses uint))
    (if (is-eq total-comms u0)
        u0
        (/ (* total-responses u100) total-comms)
    )
)

;; Public Functions

;; Client Management

(define-public (register-client 
    (name (string-utf8 100))
    (email (string-ascii 100))
    (phone (string-ascii 20))
    (preferred-channel uint)
    (opt-in-reminders bool)
    (opt-in-health-updates bool)
    (language (string-ascii 10))
)
    (let
        (
            (new-client-id (+ (var-get client-id-nonce) u1))
        )
        ;; Check if client already exists
        (asserts! (is-none (map-get? client-principals { owner: tx-sender })) err-already-exists)
        
        ;; Validate channel
        (asserts! (and (>= preferred-channel u1) (<= preferred-channel u4)) err-invalid-input)
        
        ;; Create client profile
        (map-set clients
            { client-id: new-client-id }
            {
                owner: tx-sender,
                name: name,
                email: email,
                phone: phone,
                preferred-channel: preferred-channel,
                opt-in-reminders: opt-in-reminders,
                opt-in-health-updates: opt-in-health-updates,
                opt-in-general: true,
                language: language,
                engagement-score: u0,
                total-communications: u0,
                total-responses: u0,
                created-at: block-height,
                active: true
            }
        )
        
        ;; Create principal lookup
        (map-set client-principals
            { owner: tx-sender }
            { client-id: new-client-id }
        )
        
        ;; Update nonce
        (var-set client-id-nonce new-client-id)
        
        (ok new-client-id)
    )
)

(define-public (update-preferences
    (client-id uint)
    (preferred-channel uint)
    (opt-in-reminders bool)
    (opt-in-health-updates bool)
    (opt-in-general bool)
)
    (let
        (
            (client (unwrap! (map-get? clients { client-id: client-id }) err-not-found))
        )
        ;; Verify ownership
        (asserts! (is-eq tx-sender (get owner client)) err-unauthorized)
        
        ;; Validate channel
        (asserts! (and (>= preferred-channel u1) (<= preferred-channel u4)) err-invalid-input)
        
        ;; Update preferences
        (map-set clients
            { client-id: client-id }
            (merge client {
                preferred-channel: preferred-channel,
                opt-in-reminders: opt-in-reminders,
                opt-in-health-updates: opt-in-health-updates,
                opt-in-general: opt-in-general
            })
        )
        
        (ok true)
    )
)

;; Communication Operations

(define-public (send-communication
    (client-id uint)
    (comm-type uint)
    (channel uint)
    (subject (string-utf8 200))
    (pet-id uint)
)
    (let
        (
            (client (unwrap! (map-get? clients { client-id: client-id }) err-not-found))
            (new-comm-id (+ (var-get communication-id-nonce) u1))
            (new-total-comms (+ (get total-communications client) u1))
        )
        ;; Verify authorization
        (asserts! (is-authorized tx-sender) err-unauthorized)
        
        ;; Verify client is active
        (asserts! (get active client) err-inactive)
        
        ;; Check opt-in based on communication type
        (asserts! 
            (if (is-eq comm-type type-reminder)
                (get opt-in-reminders client)
                (if (is-eq comm-type type-health-update)
                    (get opt-in-health-updates client)
                    (get opt-in-general client)
                )
            )
            err-unauthorized
        )
        
        ;; Create communication record
        (map-set communications
            { communication-id: new-comm-id }
            {
                client-id: client-id,
                comm-type: comm-type,
                channel: channel,
                subject: subject,
                status: status-sent,
                sent-at: block-height,
                delivered-at: u0,
                responded-at: u0,
                pet-id: pet-id,
                created-by: tx-sender
            }
        )
        
        ;; Update client statistics
        (map-set clients
            { client-id: client-id }
            (merge client {
                total-communications: new-total-comms,
                engagement-score: (calculate-engagement new-total-comms (get total-responses client))
            })
        )
        
        ;; Update nonce
        (var-set communication-id-nonce new-comm-id)
        
        (ok new-comm-id)
    )
)

(define-public (update-communication-status
    (communication-id uint)
    (new-status uint)
)
    (let
        (
            (comm (unwrap! (map-get? communications { communication-id: communication-id }) err-not-found))
        )
        ;; Verify authorization
        (asserts! (is-authorized tx-sender) err-unauthorized)
        
        ;; Update status with timestamp
        (map-set communications
            { communication-id: communication-id }
            (merge comm {
                status: new-status,
                delivered-at: (if (is-eq new-status status-delivered) block-height (get delivered-at comm)),
                responded-at: (if (is-eq new-status status-responded) block-height (get responded-at comm))
            })
        )
        
        ;; If responded, update client response count
        (if (is-eq new-status status-responded)
            (let
                (
                    (client (unwrap! (map-get? clients { client-id: (get client-id comm) }) err-not-found))
                    (new-responses (+ (get total-responses client) u1))
                )
                (map-set clients
                    { client-id: (get client-id comm) }
                    (merge client {
                        total-responses: new-responses,
                        engagement-score: (calculate-engagement (get total-communications client) new-responses)
                    })
                )
                (ok true)
            )
            (ok true)
        )
    )
)

;; Reminder Management

(define-public (schedule-reminder
    (client-id uint)
    (pet-id uint)
    (reminder-type (string-ascii 50))
    (channel uint)
    (schedule-hours uint)
    (recurring bool)
)
    (let
        (
            (client (unwrap! (map-get? clients { client-id: client-id }) err-not-found))
            (new-reminder-id (+ (var-get reminder-id-nonce) u1))
        )
        ;; Verify authorization
        (asserts! (is-authorized tx-sender) err-unauthorized)
        
        ;; Verify client has opted in to reminders
        (asserts! (get opt-in-reminders client) err-unauthorized)
        
        ;; Create reminder
        (map-set reminders
            { reminder-id: new-reminder-id }
            {
                client-id: client-id,
                pet-id: pet-id,
                reminder-type: reminder-type,
                channel: channel,
                schedule-hours: schedule-hours,
                next-due: (+ block-height schedule-hours),
                recurring: recurring,
                active: true,
                created-at: block-height
            }
        )
        
        ;; Update nonce
        (var-set reminder-id-nonce new-reminder-id)
        
        (ok new-reminder-id)
    )
)

(define-public (cancel-reminder (reminder-id uint))
    (let
        (
            (reminder (unwrap! (map-get? reminders { reminder-id: reminder-id }) err-not-found))
        )
        ;; Verify authorization
        (asserts! (is-authorized tx-sender) err-unauthorized)
        
        ;; Deactivate reminder
        (map-set reminders
            { reminder-id: reminder-id }
            (merge reminder { active: false })
        )
        
        (ok true)
    )
)

(define-public (update-reminder-due-date
    (reminder-id uint)
    (new-due-date uint)
)
    (let
        (
            (reminder (unwrap! (map-get? reminders { reminder-id: reminder-id }) err-not-found))
        )
        ;; Verify authorization
        (asserts! (is-authorized tx-sender) err-unauthorized)
        
        ;; Update due date
        (map-set reminders
            { reminder-id: reminder-id }
            (merge reminder { next-due: new-due-date })
        )
        
        (ok true)
    )
)

;; Pet Management

(define-public (register-pet
    (client-id uint)
    (name (string-utf8 50))
    (species (string-ascii 20))
    (breed (string-utf8 50))
    (birth-date uint)
)
    (let
        (
            (client (unwrap! (map-get? clients { client-id: client-id }) err-not-found))
            (pet-id (+ client-id u1000000)) ;; Simple pet ID generation
        )
        ;; Verify client ownership or staff authorization
        (asserts! 
            (or 
                (is-eq tx-sender (get owner client))
                (is-authorized tx-sender)
            )
            err-unauthorized
        )
        
        ;; Register pet
        (map-set pets
            { pet-id: pet-id }
            {
                client-id: client-id,
                name: name,
                species: species,
                breed: breed,
                birth-date: birth-date,
                active: true
            }
        )
        
        (ok pet-id)
    )
)

;; Administrative Functions

(define-public (authorize-staff (staff principal) (role (string-ascii 20)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set authorized-staff
            { staff: staff }
            { authorized: true, role: role }
        )
        
        (ok true)
    )
)

(define-public (revoke-staff-authorization (staff principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set authorized-staff
            { staff: staff }
            { authorized: false, role: "" }
        )
        
        (ok true)
    )
)

(define-public (set-practice-setting
    (setting-key (string-ascii 50))
    (setting-value (string-ascii 200))
)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set practice-settings
            { setting-key: setting-key }
            { setting-value: setting-value }
        )
        
        (ok true)
    )
)

(define-public (set-practice-name (name (string-ascii 100)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set practice-name name)
        (ok true)
    )
)

(define-public (set-default-reminder-hours (hours uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set default-reminder-hours hours)
        (ok true)
    )
)

;; Read-only Functions

(define-read-only (get-client (client-id uint))
    (map-get? clients { client-id: client-id })
)

(define-read-only (get-client-by-principal (owner principal))
    (match (map-get? client-principals { owner: owner })
        principal-data (map-get? clients { client-id: (get client-id principal-data) })
        none
    )
)

(define-read-only (get-communication (communication-id uint))
    (map-get? communications { communication-id: communication-id })
)

(define-read-only (get-reminder (reminder-id uint))
    (map-get? reminders { reminder-id: reminder-id })
)

(define-read-only (get-pet (pet-id uint))
    (map-get? pets { pet-id: pet-id })
)

(define-read-only (get-engagement-score (client-id uint))
    (match (map-get? clients { client-id: client-id })
        client (ok (get engagement-score client))
        err-not-found
    )
)

(define-read-only (get-client-communication-count (client-id uint))
    (match (map-get? clients { client-id: client-id })
        client (ok (get total-communications client))
        err-not-found
    )
)

(define-read-only (get-client-response-count (client-id uint))
    (match (map-get? clients { client-id: client-id })
        client (ok (get total-responses client))
        err-not-found
    )
)

(define-read-only (get-practice-name)
    (ok (var-get practice-name))
)

(define-read-only (get-default-reminder-hours)
    (ok (var-get default-reminder-hours))
)

(define-read-only (is-staff-authorized (staff principal))
    (default-to false (get authorized (map-get? authorized-staff { staff: staff })))
)

(define-read-only (get-practice-setting (setting-key (string-ascii 50)))
    (map-get? practice-settings { setting-key: setting-key })
)

(define-read-only (get-client-id-nonce)
    (ok (var-get client-id-nonce))
)

(define-read-only (get-communication-id-nonce)
    (ok (var-get communication-id-nonce))
)

(define-read-only (get-reminder-id-nonce)
    (ok (var-get reminder-id-nonce))
)


;; title: client-communication-manager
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

