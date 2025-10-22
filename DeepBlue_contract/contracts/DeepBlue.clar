;; title: DeepBlue
;; version: 1.0.0
;; summary: Deep ocean technology tracker for submersible innovation, seabed mapping, and underwater resource exploration
;; description: This smart contract manages and tracks deep ocean technology projects, including submersibles,
;;              seabed mapping initiatives, and underwater resource exploration activities.

;; traits
;;

;; token definitions
;;

;; constants
;;

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROJECT-NOT-FOUND (err u101))
(define-constant ERR-PROJECT-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-DEPTH (err u103))
(define-constant ERR-INVALID-STATUS (err u104))
(define-constant ERR-RESOURCE-NOT-FOUND (err u105))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Project status constants
(define-constant STATUS-PLANNED u1)
(define-constant STATUS-ACTIVE u2)
(define-constant STATUS-COMPLETED u3)
(define-constant STATUS-SUSPENDED u4)

;; Project type constants
(define-constant TYPE-SUBMERSIBLE u1)
(define-constant TYPE-SEABED-MAPPING u2)
(define-constant TYPE-RESOURCE-EXPLORATION u3)

;; data vars
;;

(define-data-var project-counter uint u0)
(define-data-var resource-counter uint u0)

;; data maps
;;

;; Ocean technology projects
(define-map projects
    uint
    {
        project-id: uint,
        project-name: (string-ascii 100),
        project-type: uint,
        owner: principal,
        depth-meters: uint,
        latitude: int,
        longitude: int,
        status: uint,
        created-at: uint,
        updated-at: uint,
        description: (string-utf8 500)
    }
)

;; Underwater resources discovered
(define-map resources
    uint
    {
        resource-id: uint,
        project-id: uint,
        resource-type: (string-ascii 50),
        quantity-estimate: uint,
        depth-meters: uint,
        latitude: int,
        longitude: int,
        discovered-by: principal,
        discovered-at: uint,
        notes: (string-utf8 300)
    }
)

;; Project collaborators
(define-map collaborators
    { project-id: uint, collaborator: principal }
    { authorized: bool, added-at: uint }
)

;; Project milestones
(define-map milestones
    { project-id: uint, milestone-id: uint }
    {
        description: (string-utf8 200),
        completed: bool,
        completed-at: (optional uint)
    }
)

;; public functions
;;

;; Register a new ocean technology project
(define-public (register-project
    (project-name (string-ascii 100))
    (project-type uint)
    (depth-meters uint)
    (latitude int)
    (longitude int)
    (description (string-utf8 500)))
    (let
        (
            (new-project-id (+ (var-get project-counter) u1))
        )
        ;; Validate project type
        (asserts! (or (is-eq project-type TYPE-SUBMERSIBLE)
                      (is-eq project-type TYPE-SEABED-MAPPING)
                      (is-eq project-type TYPE-RESOURCE-EXPLORATION))
                  ERR-INVALID-STATUS)

        ;; Validate depth
        (asserts! (> depth-meters u0) ERR-INVALID-DEPTH)

        ;; Create project
        (map-set projects new-project-id
            {
                project-id: new-project-id,
                project-name: project-name,
                project-type: project-type,
                owner: tx-sender,
                depth-meters: depth-meters,
                latitude: latitude,
                longitude: longitude,
                status: STATUS-PLANNED,
                created-at: stacks-block-height,
                updated-at: stacks-block-height,
                description: description
            }
        )

        ;; Increment counter
        (var-set project-counter new-project-id)

        (ok new-project-id)
    )
)

;; Update project status
(define-public (update-project-status (project-id uint) (new-status uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
        )
        ;; Check authorization
        (asserts! (or (is-eq (get owner project) tx-sender)
                      (is-authorized-collaborator project-id tx-sender))
                  ERR-NOT-AUTHORIZED)

        ;; Validate status
        (asserts! (or (is-eq new-status STATUS-PLANNED)
                      (is-eq new-status STATUS-ACTIVE)
                      (is-eq new-status STATUS-COMPLETED)
                      (is-eq new-status STATUS-SUSPENDED))
                  ERR-INVALID-STATUS)

        ;; Update project
        (map-set projects project-id
            (merge project {
                status: new-status,
                updated-at: stacks-block-height
            })
        )

        (ok true)
    )
)

;; Register a discovered underwater resource
(define-public (register-resource
    (project-id uint)
    (resource-type (string-ascii 50))
    (quantity-estimate uint)
    (depth-meters uint)
    (latitude int)
    (longitude int)
    (notes (string-utf8 300)))
    (let
        (
            (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
            (new-resource-id (+ (var-get resource-counter) u1))
        )
        ;; Check authorization
        (asserts! (or (is-eq (get owner project) tx-sender)
                      (is-authorized-collaborator project-id tx-sender))
                  ERR-NOT-AUTHORIZED)

        ;; Validate depth
        (asserts! (> depth-meters u0) ERR-INVALID-DEPTH)

        ;; Create resource entry
        (map-set resources new-resource-id
            {
                resource-id: new-resource-id,
                project-id: project-id,
                resource-type: resource-type,
                quantity-estimate: quantity-estimate,
                depth-meters: depth-meters,
                latitude: latitude,
                longitude: longitude,
                discovered-by: tx-sender,
                discovered-at: stacks-block-height,
                notes: notes
            }
        )

        ;; Increment counter
        (var-set resource-counter new-resource-id)

        (ok new-resource-id)
    )
)

;; Add a collaborator to a project
(define-public (add-collaborator (project-id uint) (collaborator principal))
    (let
        (
            (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
        )
        ;; Only project owner can add collaborators
        (asserts! (is-eq (get owner project) tx-sender) ERR-NOT-AUTHORIZED)

        ;; Add collaborator
        (map-set collaborators
            { project-id: project-id, collaborator: collaborator }
            { authorized: true, added-at: stacks-block-height }
        )

        (ok true)
    )
)

;; Remove a collaborator from a project
(define-public (remove-collaborator (project-id uint) (collaborator principal))
    (let
        (
            (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
        )
        ;; Only project owner can remove collaborators
        (asserts! (is-eq (get owner project) tx-sender) ERR-NOT-AUTHORIZED)

        ;; Remove collaborator
        (map-delete collaborators { project-id: project-id, collaborator: collaborator })

        (ok true)
    )
)

;; Add a milestone to a project
(define-public (add-milestone
    (project-id uint)
    (milestone-id uint)
    (description (string-utf8 200)))
    (let
        (
            (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
        )
        ;; Check authorization
        (asserts! (or (is-eq (get owner project) tx-sender)
                      (is-authorized-collaborator project-id tx-sender))
                  ERR-NOT-AUTHORIZED)

        ;; Add milestone
        (map-set milestones
            { project-id: project-id, milestone-id: milestone-id }
            {
                description: description,
                completed: false,
                completed-at: none
            }
        )

        (ok true)
    )
)

;; Mark milestone as completed
(define-public (complete-milestone (project-id uint) (milestone-id uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
            (milestone (unwrap! (map-get? milestones { project-id: project-id, milestone-id: milestone-id }) ERR-PROJECT-NOT-FOUND))
        )
        ;; Check authorization
        (asserts! (or (is-eq (get owner project) tx-sender)
                      (is-authorized-collaborator project-id tx-sender))
                  ERR-NOT-AUTHORIZED)

        ;; Update milestone
        (map-set milestones
            { project-id: project-id, milestone-id: milestone-id }
            (merge milestone {
                completed: true,
                completed-at: (some stacks-block-height)
            })
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get project details
(define-read-only (get-project (project-id uint))
    (ok (map-get? projects project-id))
)

;; Get resource details
(define-read-only (get-resource (resource-id uint))
    (ok (map-get? resources resource-id))
)

;; Get total number of projects
(define-read-only (get-project-count)
    (ok (var-get project-counter))
)

;; Get total number of resources
(define-read-only (get-resource-count)
    (ok (var-get resource-counter))
)

;; Check if a principal is an authorized collaborator
(define-read-only (is-authorized-collaborator (project-id uint) (collaborator principal))
    (match (map-get? collaborators { project-id: project-id, collaborator: collaborator })
        collab-info (get authorized collab-info)
        false
    )
)

;; Get collaborator information
(define-read-only (get-collaborator-info (project-id uint) (collaborator principal))
    (ok (map-get? collaborators { project-id: project-id, collaborator: collaborator }))
)

;; Get milestone information
(define-read-only (get-milestone (project-id uint) (milestone-id uint))
    (ok (map-get? milestones { project-id: project-id, milestone-id: milestone-id }))
)

;; Check if caller is contract owner
(define-read-only (is-contract-owner)
    (ok (is-eq tx-sender CONTRACT-OWNER))
)

;; private functions
;;
