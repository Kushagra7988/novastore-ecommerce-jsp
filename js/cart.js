/**
 * NovaStore Shopping Cart & Storefront Interaction Manager
 * Handles local persistence, cart calculations, modals, and instant client-side filtering.
 */

const Cart = {
    STORAGE_KEY: "novastore_cart",

    // Get current cart from localStorage
    getItems: function () {
        try {
            const data = localStorage.getItem(this.STORAGE_KEY);
            return data ? JSON.parse(data) : [];
        } catch (e) {
            console.error("Failed to parse cart storage", e);
            return [];
        }
    },

    // Save cart to localStorage
    saveItems: function (items) {
        localStorage.setItem(this.STORAGE_KEY, JSON.stringify(items));
        this.updateCartBadge();
    },

    // Add product to cart
    addItem: function (product) {
        const items = this.getItems();
        const existing = items.find(item => item.id === product.id);

        if (existing) {
            existing.quantity += (product.quantity || 1);
        } else {
            items.push({
                id: product.id,
                name: product.name,
                category: product.category,
                price: parseFloat(product.price),
                image_url: product.image_url,
                quantity: product.quantity || 1
            });
        }

        this.saveItems(items);
        this.showToast(`"${product.name}" added to cart!`);
        this.renderCartModal();
    },

    // Remove single product
    removeItem: function (productId) {
        let items = this.getItems();
        items = items.filter(item => item.id !== productId);
        this.saveItems(items);
        this.renderCartModal();
    },

    // Update quantity
    updateQuantity: function (productId, delta) {
        const items = this.getItems();
        const item = items.find(i => i.id === productId);

        if (item) {
            item.quantity += delta;
            if (item.quantity <= 0) {
                this.removeItem(productId);
                return;
            }
        }

        this.saveItems(items);
        this.renderCartModal();
    },

    // Clear entire cart
    clearCart: function () {
        localStorage.removeItem(this.STORAGE_KEY);
        this.updateCartBadge();
        this.renderCartModal();
    },

    // Calculate totals
    getTotals: function () {
        const items = this.getItems();
        const subtotal = items.reduce((sum, item) => sum + (item.price * item.quantity), 0);
        const shipping = subtotal > 99 || subtotal === 0 ? 0 : 9.99;
        const tax = subtotal * 0.05; // 5% estimated tax
        const total = subtotal + shipping + tax;

        return {
            subtotal: subtotal.toFixed(2),
            shipping: shipping.toFixed(2),
            tax: tax.toFixed(2),
            total: total.toFixed(2),
            itemCount: items.reduce((sum, item) => sum + item.quantity, 0)
        };
    },

    // Update badge in navbar
    updateCartBadge: function () {
        const badge = document.getElementById("cartCountBadge");
        if (badge) {
            const totals = this.getTotals();
            badge.textContent = totals.itemCount;
            badge.style.display = totals.itemCount > 0 ? "inline-block" : "none";
        }
    },

    // Render cart modal content
    renderCartModal: function () {
        const container = document.getElementById("cartItemsContainer");
        const emptyAlert = document.getElementById("cartEmptyAlert");
        const checkoutBtn = document.getElementById("proceedToCheckoutBtn");
        const totals = this.getTotals();

        if (!container) return;

        const items = this.getItems();

        if (items.length === 0) {
            if (emptyAlert) emptyAlert.classList.remove("d-none");
            container.innerHTML = "";
            if (checkoutBtn) checkoutBtn.disabled = true;
        } else {
            if (emptyAlert) emptyAlert.classList.add("d-none");
            if (checkoutBtn) checkoutBtn.disabled = false;

            let html = '<div class="table-responsive"><table class="table align-middle"><tbody>';
            items.forEach(item => {
                const itemTotal = (item.price * item.quantity).toFixed(2);
                html += `
                    <tr>
                        <td style="width: 60px;">
                            <img src="${item.image_url}" alt="${item.name}" class="rounded" style="width: 50px; height: 50px; object-fit: cover;">
                        </td>
                        <td>
                            <h6 class="mb-0 fw-bold text-dark text-truncate" style="max-width: 200px;">${item.name}</h6>
                            <small class="text-muted">$${item.price.toFixed(2)} each</small>
                        </td>
                        <td class="text-center" style="width: 130px;">
                            <div class="input-group input-group-sm">
                                <button class="btn btn-outline-secondary" type="button" onclick="Cart.updateQuantity(${item.id}, -1)">-</button>
                                <span class="input-group-text bg-white px-3 fw-bold">${item.quantity}</span>
                                <button class="btn btn-outline-secondary" type="button" onclick="Cart.updateQuantity(${item.id}, 1)">+</button>
                            </div>
                        </td>
                        <td class="text-end fw-bold text-dark" style="width: 90px;">
                            $${itemTotal}
                        </td>
                        <td class="text-end" style="width: 40px;">
                            <button class="btn btn-sm text-danger" onclick="Cart.removeItem(${item.id})" title="Remove item">
                                <i class="bi bi-trash"></i>
                            </button>
                        </td>
                    </tr>
                `;
            });
            html += '</tbody></table></div>';
            container.innerHTML = html;
        }

        // Update pricing labels in modal
        const subtotalEl = document.getElementById("cartSubtotalDisplay");
        const shippingEl = document.getElementById("cartShippingDisplay");
        const taxEl = document.getElementById("cartTaxDisplay");
        const totalEl = document.getElementById("cartTotalDisplay");

        if (subtotalEl) subtotalEl.textContent = "$" + totals.subtotal;
        if (shippingEl) shippingEl.textContent = totals.shipping === "0.00" ? "FREE" : "$" + totals.shipping;
        if (taxEl) taxEl.textContent = "$" + totals.tax;
        if (totalEl) totalEl.textContent = "$" + totals.total;

        // Populate hidden JSON in Checkout Form if present
        const checkoutJsonInput = document.getElementById("checkoutCartData");
        const checkoutTotalInput = document.getElementById("checkoutTotalAmount");
        if (checkoutJsonInput) checkoutJsonInput.value = JSON.stringify(items);
        if (checkoutTotalInput) checkoutTotalInput.value = totals.total;
    },

    // Show toast message
    showToast: function (message) {
        const toastEl = document.getElementById("cartToast");
        const toastMsg = document.getElementById("toastMessage");
        if (toastEl && toastMsg) {
            toastMsg.textContent = message;
            const toast = new bootstrap.Toast(toastEl, { delay: 2500 });
            toast.show();
        }
    },

    // Direct Buy Now feature
    buyNow: function (product) {
        this.addItem(product);
        const cartModalEl = document.getElementById("cartModal");
        if (cartModalEl) {
            const modal = bootstrap.Modal.getInstance(cartModalEl) || new bootstrap.Modal(cartModalEl);
            modal.show();
        }
    }
};

// -------------------------------------------------------------
// Live Instant Search & Filter in Product Grid
// -------------------------------------------------------------
document.addEventListener("DOMContentLoaded", function () {
    Cart.updateCartBadge();
    Cart.renderCartModal();

    const liveSearchInput = document.getElementById("liveSearchInput");
    const productCards = document.querySelectorAll(".product-col");
    const countDisplay = document.getElementById("visibleProductCount");

    if (liveSearchInput && productCards.length > 0) {
        liveSearchInput.addEventListener("input", function () {
            const query = this.value.toLowerCase().trim();
            let visibleCount = 0;

            productCards.forEach(col => {
                const name = col.getAttribute("data-name") || "";
                const category = col.getAttribute("data-category") || "";
                const desc = col.getAttribute("data-desc") || "";

                if (name.includes(query) || category.includes(query) || desc.includes(query)) {
                    col.style.display = "";
                    visibleCount++;
                } else {
                    col.style.display = "none";
                }
            });

            if (countDisplay) {
                countDisplay.textContent = visibleCount;
            }
        });
    }

    // Checkout modal trigger setup
    const proceedToCheckoutBtn = document.getElementById("proceedToCheckoutBtn");
    if (proceedToCheckoutBtn) {
        proceedToCheckoutBtn.addEventListener("click", function () {
            const cartModalEl = document.getElementById("cartModal");
            const checkoutModalEl = document.getElementById("checkoutModal");

            const cartModal = bootstrap.Modal.getInstance(cartModalEl);
            if (cartModal) cartModal.hide();

            const checkoutModal = new bootstrap.Modal(checkoutModalEl);
            checkoutModal.show();
        });
    }
});
