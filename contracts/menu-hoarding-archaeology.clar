;; Menu Hoarding Archaeology Contract
;; Carbon dates menus from restaurants that closed in 2019

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-date (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-unauthorized (err u105))

;; Data Variables
(define-data-var menu-count uint u0)
(define-data-var total-closed-restaurants uint u0)
(define-data-var base-closure-year uint u2019)

;; Data Maps
(define-map menus
    { menu-id: uint }
    {
        restaurant-name: (string-ascii 100),
        menu-date: uint,
        closure-date: uint,
        menu-hash: (buff 32),
        owner: principal,
        is-verified: bool,
        collection-date: uint,
        condition: (string-ascii 20),
        historical-value: uint
    }
)

(define-map restaurant-status
    { restaurant-name: (string-ascii 100) }
    {
        is-closed: bool,
        closure-year: uint,
        total-menus: uint,
        last-known-address: (string-ascii 200)
    }
)

(define-map owner-menus
    { owner: principal }
    { menu-ids: (list 100 uint) }
)

(define-map menu-metadata
    { menu-id: uint }
    {
        item-count: uint,
        price-range: (string-ascii 20),
        cuisine-type: (string-ascii 50),
        notes: (string-ascii 500)
    }
)

;; Private Functions
(define-private (is-contract-owner)
    (is-eq tx-sender contract-owner)
)

(define-private (calculate-days-since (timestamp uint))
    (let
        (
            (current-time stacks-block-height)
            (time-diff (- current-time timestamp))
        )
        time-diff
    )
)

(define-private (assess-historical-value (menu-age uint) (is-closed bool))
    (if is-closed
        (if (>= menu-age u10000)
            u100
            (if (>= menu-age u5000)
                u75
                u50
            )
        )
        u25
    )
)

;; Public Functions

;; Register a new menu in the collection
(define-public (register-menu 
    (restaurant-name (string-ascii 100))
    (menu-date uint)
    (closure-date uint)
    (menu-hash (buff 32))
    (condition (string-ascii 20))
)
    (let
        (
            (new-menu-id (+ (var-get menu-count) u1))
            (current-owner-menus (default-to { menu-ids: (list) } (map-get? owner-menus { owner: tx-sender })))
        )
        ;; Validate dates
        (asserts! (> menu-date u0) err-invalid-date)
        (asserts! (>= closure-date menu-date) err-invalid-date)
        
        ;; Store menu data
        (map-set menus
            { menu-id: new-menu-id }
            {
                restaurant-name: restaurant-name,
                menu-date: menu-date,
                closure-date: closure-date,
                menu-hash: menu-hash,
                owner: tx-sender,
                is-verified: false,
                collection-date: stacks-block-height,
                condition: condition,
                historical-value: (assess-historical-value (calculate-days-since menu-date) true)
            }
        )
        
        ;; Update menu count
        (var-set menu-count new-menu-id)
        
        ;; Update owner's menu list
        (map-set owner-menus
            { owner: tx-sender }
            { menu-ids: (unwrap-panic (as-max-len? (append (get menu-ids current-owner-menus) new-menu-id) u100)) }
        )
        
        (ok new-menu-id)
    )
)

;; Update restaurant status
(define-public (update-restaurant-status
    (restaurant-name (string-ascii 100))
    (is-closed bool)
    (closure-year uint)
    (last-known-address (string-ascii 200))
)
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        
        (match (map-get? restaurant-status { restaurant-name: restaurant-name })
            existing-status
                (map-set restaurant-status
                    { restaurant-name: restaurant-name }
                    {
                        is-closed: is-closed,
                        closure-year: closure-year,
                        total-menus: (+ (get total-menus existing-status) u1),
                        last-known-address: last-known-address
                    }
                )
            (map-set restaurant-status
                { restaurant-name: restaurant-name }
                {
                    is-closed: is-closed,
                    closure-year: closure-year,
                    total-menus: u1,
                    last-known-address: last-known-address
                }
            )
        )
        
        (if is-closed
            (var-set total-closed-restaurants (+ (var-get total-closed-restaurants) u1))
            true
        )
        
        (ok true)
    )
)

;; Verify menu authenticity
(define-public (verify-menu (menu-id uint))
    (let
        (
            (menu (unwrap! (map-get? menus { menu-id: menu-id }) err-not-found))
        )
        (asserts! (is-contract-owner) err-owner-only)
        
        (map-set menus
            { menu-id: menu-id }
            (merge menu { is-verified: true })
        )
        
        (ok true)
    )
)

;; Add menu metadata
(define-public (add-menu-metadata
    (menu-id uint)
    (item-count uint)
    (price-range (string-ascii 20))
    (cuisine-type (string-ascii 50))
    (notes (string-ascii 500))
)
    (let
        (
            (menu (unwrap! (map-get? menus { menu-id: menu-id }) err-not-found))
        )
        (asserts! (is-eq (get owner menu) tx-sender) err-unauthorized)
        
        (map-set menu-metadata
            { menu-id: menu-id }
            {
                item-count: item-count,
                price-range: price-range,
                cuisine-type: cuisine-type,
                notes: notes
            }
        )
        
        (ok true)
    )
)

;; Calculate menu age in blocks
(define-public (calculate-menu-age (menu-id uint))
    (let
        (
            (menu (unwrap! (map-get? menus { menu-id: menu-id }) err-not-found))
            (age (calculate-days-since (get menu-date menu)))
        )
        (ok age)
    )
)

;; Read-only Functions

;; Get menu data
(define-read-only (get-menu-data (menu-id uint))
    (map-get? menus { menu-id: menu-id })
)

;; Get restaurant status
(define-read-only (get-restaurant-status (restaurant-name (string-ascii 100)))
    (map-get? restaurant-status { restaurant-name: restaurant-name })
)

;; Get menu metadata
(define-read-only (get-menu-metadata (menu-id uint))
    (map-get? menu-metadata { menu-id: menu-id })
)

;; Get owner's menus
(define-read-only (get-owner-menus (owner principal))
    (map-get? owner-menus { owner: owner })
)

;; Get total menu count
(define-read-only (get-menu-count)
    (ok (var-get menu-count))
)

;; Get total closed restaurants
(define-read-only (get-closed-restaurant-count)
    (ok (var-get total-closed-restaurants))
)

;; Check if menu is verified
(define-read-only (is-menu-verified (menu-id uint))
    (match (map-get? menus { menu-id: menu-id })
        menu (ok (get is-verified menu))
        err-not-found
    )
)

;; Get historical value of menu
(define-read-only (get-historical-value (menu-id uint))
    (match (map-get? menus { menu-id: menu-id })
        menu (ok (get historical-value menu))
        err-not-found
    )
)

