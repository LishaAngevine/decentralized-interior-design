;; Designer Registry Contract
;; Manages interior designer profiles, portfolios, credentials, ratings, and availability

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-not-verified (err u105))
(define-constant err-invalid-rating (err u106))

;; Data Variables
(define-data-var designer-count uint u0)
(define-data-var project-count uint u0)

;; Data Maps
;; Designer profile storage
(define-map designers
    principal
    {
        name: (string-ascii 100),
        specialty: (string-ascii 50),
        bio: (string-utf8 500),
        portfolio-url: (string-ascii 200),
        years-experience: uint,
        hourly-rate: uint,
        is-verified: bool,
        is-available: bool,
        total-projects: uint,
        rating-sum: uint,
        rating-count: uint,
        registered-at: uint
    }
)

;; Designer credentials tracking
(define-map designer-credentials
    principal
    {
        education: (string-utf8 200),
        certifications: (string-utf8 300),
        licenses: (string-utf8 200),
        portfolio-items: uint
    }
)

;; Project tracking for designers
(define-map projects
    uint
    {
        designer: principal,
        client: principal,
        title: (string-utf8 100),
        description: (string-utf8 500),
        budget: uint,
        status: (string-ascii 20),
        started-at: uint,
        completed-at: uint,
        is-completed: bool
    }
)

;; Rating tracking
(define-map project-ratings
    uint
    {
        project-id: uint,
        designer: principal,
        client: principal,
        rating: uint,
        review: (string-utf8 500),
        rated-at: uint
    }
)

;; Availability schedule
(define-map designer-availability
    principal
    {
        max-concurrent-projects: uint,
        current-projects: uint,
        next-available-date: uint
    }
)

;; Read-only functions
(define-read-only (get-designer (designer principal))
    (ok (map-get? designers designer))
)

(define-read-only (get-designer-credentials (designer principal))
    (ok (map-get? designer-credentials designer))
)

(define-read-only (get-project (project-id uint))
    (ok (map-get? projects project-id))
)

(define-read-only (get-designer-availability (designer principal))
    (ok (map-get? designer-availability designer))
)

(define-read-only (get-designer-rating (designer principal))
    (let (
        (designer-data (unwrap! (map-get? designers designer) (err err-not-found)))
    )
    (ok {
        average-rating: (if (> (get rating-count designer-data) u0)
            (/ (get rating-sum designer-data) (get rating-count designer-data))
            u0
        ),
        total-ratings: (get rating-count designer-data)
    }))
)

(define-read-only (get-designer-count)
    (ok (var-get designer-count))
)

(define-read-only (get-project-count)
    (ok (var-get project-count))
)

(define-read-only (is-designer-verified (designer principal))
    (match (map-get? designers designer)
        designer-data (ok (get is-verified designer-data))
        (ok false)
    )
)

;; Public functions
;; Register as a new designer
(define-public (register-designer 
    (name (string-ascii 100))
    (specialty (string-ascii 50))
    (bio (string-utf8 500))
    (portfolio-url (string-ascii 200))
    (years-experience uint)
    (hourly-rate uint)
)
    (let (
        (designer tx-sender)
    )
    (asserts! (is-none (map-get? designers designer)) err-already-exists)
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> (len specialty) u0) err-invalid-input)
    
    (map-set designers designer {
        name: name,
        specialty: specialty,
        bio: bio,
        portfolio-url: portfolio-url,
        years-experience: years-experience,
        hourly-rate: hourly-rate,
        is-verified: false,
        is-available: true,
        total-projects: u0,
        rating-sum: u0,
        rating-count: u0,
        registered-at: stacks-block-height
    })
    
    (map-set designer-availability designer {
        max-concurrent-projects: u3,
        current-projects: u0,
        next-available-date: stacks-block-height
    })
    
    (var-set designer-count (+ (var-get designer-count) u1))
    (ok true))
)

;; Update designer profile
(define-public (update-profile
    (bio (string-utf8 500))
    (portfolio-url (string-ascii 200))
    (hourly-rate uint)
    (is-available bool)
)
    (let (
        (designer tx-sender)
        (existing-designer (unwrap! (map-get? designers designer) err-not-found))
    )
    
    (map-set designers designer (merge existing-designer {
        bio: bio,
        portfolio-url: portfolio-url,
        hourly-rate: hourly-rate,
        is-available: is-available
    }))
    
    (ok true))
)

;; Add or update designer credentials
(define-public (update-credentials
    (education (string-utf8 200))
    (certifications (string-utf8 300))
    (licenses (string-utf8 200))
)
    (let (
        (designer tx-sender)
    )
    (asserts! (is-some (map-get? designers designer)) err-not-found)
    
    (map-set designer-credentials designer {
        education: education,
        certifications: certifications,
        licenses: licenses,
        portfolio-items: u0
    })
    
    (ok true))
)

;; Create a new project
(define-public (create-project
    (designer principal)
    (title (string-utf8 100))
    (description (string-utf8 500))
    (budget uint)
)
    (let (
        (client tx-sender)
        (project-id (+ (var-get project-count) u1))
        (designer-data (unwrap! (map-get? designers designer) err-not-found))
    )
    
    (asserts! (get is-verified designer-data) err-not-verified)
    (asserts! (get is-available designer-data) err-unauthorized)
    (asserts! (> (len title) u0) err-invalid-input)
    
    (map-set projects project-id {
        designer: designer,
        client: client,
        title: title,
        description: description,
        budget: budget,
        status: "active",
        started-at: stacks-block-height,
        completed-at: u0,
        is-completed: false
    })
    
    (var-set project-count project-id)
    (ok project-id))
)

;; Complete a project
(define-public (complete-project (project-id uint))
    (let (
        (project-data (unwrap! (map-get? projects project-id) err-not-found))
        (designer (get designer project-data))
        (designer-data (unwrap! (map-get? designers designer) err-not-found))
    )
    
    (asserts! (is-eq tx-sender designer) err-unauthorized)
    (asserts! (not (get is-completed project-data)) err-invalid-input)
    
    (map-set projects project-id (merge project-data {
        status: "completed",
        completed-at: stacks-block-height,
        is-completed: true
    }))
    
    (map-set designers designer (merge designer-data {
        total-projects: (+ (get total-projects designer-data) u1)
    }))
    
    (ok true))
)

;; Rate a designer after project completion
(define-public (rate-designer
    (project-id uint)
    (rating uint)
    (review (string-utf8 500))
)
    (let (
        (client tx-sender)
        (project-data (unwrap! (map-get? projects project-id) err-not-found))
        (designer (get designer project-data))
        (designer-data (unwrap! (map-get? designers designer) err-not-found))
    )
    
    (asserts! (is-eq client (get client project-data)) err-unauthorized)
    (asserts! (get is-completed project-data) err-invalid-input)
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    
    (map-set project-ratings project-id {
        project-id: project-id,
        designer: designer,
        client: client,
        rating: rating,
        review: review,
        rated-at: stacks-block-height
    })
    
    (map-set designers designer (merge designer-data {
        rating-sum: (+ (get rating-sum designer-data) rating),
        rating-count: (+ (get rating-count designer-data) u1)
    }))
    
    (ok true))
)

;; Update availability settings
(define-public (update-availability
    (max-concurrent-projects uint)
    (next-available-date uint)
)
    (let (
        (designer tx-sender)
        (existing-availability (unwrap! (map-get? designer-availability designer) err-not-found))
    )
    
    (map-set designer-availability designer (merge existing-availability {
        max-concurrent-projects: max-concurrent-projects,
        next-available-date: next-available-date
    }))
    
    (ok true))
)

;; Admin function to verify a designer
(define-public (verify-designer (designer principal))
    (let (
        (designer-data (unwrap! (map-get? designers designer) err-not-found))
    )
    
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set designers designer (merge designer-data {
        is-verified: true
    }))
    
    (ok true))
)

