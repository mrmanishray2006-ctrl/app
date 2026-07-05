/* ==========================================================================
   Smart QR Billing & Store Management - Interactive Simulator Script
   ========================================================================== */

// ── In-Memory Product Database (Shared between Customer & Owner views) ──
let productsDB = [
    {
        id: "prod_1",
        name: "Wireless Earbuds",
        sku: "WHP-102",
        price: 1999.00,
        discount: 10, // percent
        tax: 18, // GST %
        stock: 15,
        qrPattern: [1,0,1,1,0,1,0,0,1,1,0,1,1,1,0,0,1,0,1,1,0,0,1,1,1]
    },
    {
        id: "prod_2",
        name: "Smart Fitness Band",
        sku: "SFB-044",
        price: 2499.00,
        discount: 15,
        tax: 18,
        stock: 4, // low stock initially to trigger alert
        qrPattern: [1,1,0,1,1,0,0,1,0,1,1,0,1,0,0,1,1,0,1,1,0,1,0,0,1]
    },
    {
        id: "prod_3",
        name: "Organic Coffee Beans",
        sku: "OCB-721",
        price: 499.00,
        discount: 0,
        tax: 5,
        stock: 25,
        qrPattern: [1,0,1,0,1,1,0,0,1,0,0,1,1,1,0,1,0,1,0,1,1,1,0,1,0]
    },
    {
        id: "prod_4",
        name: "Leather Cardholder",
        sku: "LCH-905",
        price: 899.00,
        discount: 20,
        tax: 12,
        stock: 1, // very low stock
        qrPattern: [1,1,1,0,0,1,0,1,0,1,0,1,1,1,0,0,1,0,1,0,1,1,0,0,1]
    }
];

// ── Customer App State ──
let cart = []; // Array of { product: Object, qty: Number }

// ── Owner App Dashboard State ──
let ownerStats = {
    grossSales: 4890.00,
    orders: 12,
    lowStockThreshold: 5
};

// ── UI References ──
const shelfContainer = document.getElementById("shelf-products-container");
const ownerInventoryContainer = document.getElementById("owner-inventory-list");
const consoleLogsContainer = document.getElementById("console-logs-container");
const clockElement = document.getElementById("sim-clock");

// ── Audio Beep Synthesizer (Uses browser Web Audio API) ──
function playScannerBeep() {
    try {
        const audioCtx = new (window.AudioContext || window.webkitAudioContext)();
        const oscillator = audioCtx.createOscillator();
        const gainNode = audioCtx.createGain();
        
        oscillator.connect(gainNode);
        gainNode.connect(audioCtx.destination);
        
        oscillator.type = "sine";
        oscillator.frequency.setValueAtTime(1600, audioCtx.currentTime); // High pitch beep
        gainNode.gain.setValueAtTime(0.12, audioCtx.currentTime);
        gainNode.gain.exponentialRampToValueAtTime(0.01, audioCtx.currentTime + 0.08); // Cut off quickly
        
        oscillator.start();
        oscillator.stop(audioCtx.currentTime + 0.08);
    } catch (e) {
        console.warn("Audio Context not supported or allowed: ", e);
    }
}

// ── Clock Initialization ──
function startClock() {
    function updateTime() {
        const now = new Date();
        let hours = now.getHours().toString().padStart(2, '0');
        let minutes = now.getMinutes().toString().padStart(2, '0');
        clockElement.textContent = `${hours}:${minutes}`;
    }
    updateTime();
    setInterval(updateTime, 30000); // Update every 30 seconds
}

// ── Developer Logging Operations ──
function addConsoleLog(message, type = "info") {
    const timestamp = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', second: '2-digit' });
    const logLine = document.createElement("div");
    logLine.className = `log-line ${type === "success" ? "text-success" : type === "muted" ? "text-muted" : ""}`;
    logLine.innerHTML = `<span style="color: #64748b;">[${timestamp}]</span> ${message}`;
    consoleLogsContainer.appendChild(logLine);
    consoleLogsContainer.scrollTop = consoleLogsContainer.scrollHeight;
}

// ── Helper to draw a Custom SVG QR Code ──
function generateQRCodeSVG(pattern, color = "#0F172A") {
    let svgContent = `<svg width="48" height="48" viewBox="0 0 5 5" fill="none" xmlns="http://www.w3.org/2000/svg" shape-rendering="crispEdges">`;
    // Add square borders in the corners (like standard QR codes)
    // Corner top-left
    svgContent += `<rect x="0" y="0" width="2" height="2" fill="${color}"/>`;
    svgContent += `<rect x="0.3" y="0.3" width="1.4" height="1.4" fill="white"/>`;
    svgContent += `<rect x="0.6" y="0.6" width="0.8" height="0.8" fill="${color}"/>`;
    
    // Pattern drawing
    let index = 0;
    for (let r = 0; r < 5; r++) {
        for (let c = 0; c < 5; c++) {
            // Skip the corner top-left to avoid overwriting the marker
            if (r < 2 && c < 2) continue;
            
            // Draw random-looking grid dots based on seed pattern
            if (pattern[index] === 1) {
                svgContent += `<rect x="${c}" y="${r}" width="1" height="1" fill="${color}"/>`;
            }
            index++;
        }
    }
    svgContent += `</svg>`;
    return svgContent;
}

// ── Render Products Shelf Catalog ──
function renderProductsShelf() {
    shelfContainer.innerHTML = "";
    productsDB.forEach(product => {
        const qrSVG = generateQRCodeSVG(product.qrPattern);
        const card = document.createElement("div");
        card.className = "shelf-card";
        
        let stockLabel = "In Stock";
        let stockClass = "stock-in";
        if (product.stock <= 0) {
            stockLabel = "Out of Stock";
            stockClass = "stock-out";
        } else if (product.stock < ownerStats.lowStockThreshold) {
            stockLabel = `Low Stock (${product.stock})`;
            stockClass = "stock-low";
        } else {
            stockLabel = `Stock: ${product.stock}`;
        }
        
        card.innerHTML = `
            <div>
                <div class="shelf-card-header">
                    <span class="product-title">${product.name}</span>
                    <span class="product-sku">${product.sku}</span>
                </div>
                <div class="qr-preview-wrapper" title="${product.name} QR Code">
                    ${qrSVG}
                </div>
                <div class="product-meta-row">
                    <span class="product-price">₹${product.price.toFixed(2)}</span>
                    <span class="product-stock ${stockClass}">${stockLabel}</span>
                </div>
            </div>
            <button class="shelf-scan-btn" onclick="simulateQRScan('${product.id}')" ${product.stock <= 0 ? 'disabled' : ''}>
                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"/><circle cx="12" cy="13" r="4"/></svg>
                <span>Scan Code</span>
            </button>
        `;
        shelfContainer.appendChild(card);
    });
}

// ── Render Owner Inventory Dashboard List ──
function renderOwnerInventory() {
    ownerInventoryContainer.innerHTML = "";
    let lowStockCount = 0;
    
    productsDB.forEach(product => {
        let stockLabel = "In Stock";
        let stockClass = "stock-in";
        if (product.stock <= 0) {
            stockLabel = "Out of Stock";
            stockClass = "stock-out";
        } else if (product.stock < ownerStats.lowStockThreshold) {
            stockLabel = `Low (${product.stock} left)`;
            stockClass = "stock-low";
            lowStockCount++;
        } else {
            stockLabel = `${product.stock} units`;
        }
        
        const item = document.createElement("div");
        item.className = "inventory-item-tile";
        item.innerHTML = `
            <div class="inv-info">
                <span class="inv-name">${product.name}</span>
                <span class="inv-price">₹${product.price.toFixed(2)} | SKU: ${product.sku}</span>
            </div>
            <span class="inv-stock-pill ${stockClass}">${stockLabel}</span>
        `;
        ownerInventoryContainer.appendChild(item);
    });
    
    // Update top counts
    document.getElementById("owner-total-sales").textContent = `₹${ownerStats.grossSales.toFixed(0)}`;
    document.getElementById("owner-order-count").textContent = ownerStats.orders;
    document.getElementById("owner-low-stock-count").textContent = lowStockCount;
    document.getElementById("owner-prod-count").textContent = `${productsDB.length} Products`;
}

// ── Switch Simulator Active View ──
function switchSimulatorRole(role) {
    const custTab = document.getElementById("tab-cust-controls");
    const ownerTab = document.getElementById("tab-owner-controls");
    const custPane = document.getElementById("pane-customer-controls");
    const ownerPane = document.getElementById("pane-owner-controls");
    
    const custScreen = document.getElementById("screen-customer");
    const ownerScreen = document.getElementById("screen-owner");
    const receiptScreen = document.getElementById("screen-receipt");
    
    if (role === 'customer') {
        custTab.classList.add("active");
        ownerTab.classList.remove("active");
        custPane.classList.add("active");
        ownerPane.classList.remove("active");
        
        custScreen.classList.add("active-screen");
        ownerScreen.classList.remove("active-screen");
        receiptScreen.classList.remove("active-screen");
        
        addConsoleLog("Switched to Customer Simulator. Ready to scan QR codes.", "muted");
    } else {
        custTab.classList.remove("active");
        ownerTab.classList.add("active");
        custPane.classList.remove("active");
        ownerPane.classList.add("active");
        
        custScreen.classList.remove("active-screen");
        ownerScreen.classList.add("active-screen");
        receiptScreen.classList.remove("active-screen");
        
        // Render inventory list update
        renderOwnerInventory();
        addConsoleLog("Switched to Owner Dashboard. Admin controls loaded.", "muted");
    }
}

// ── Simulate QR Code Scan ──
function simulateQRScan(productId) {
    const product = productsDB.find(p => p.id === productId);
    if (!product || product.stock <= 0) return;
    
    const scannerOverlay = document.getElementById("scanner-viewfinder");
    
    // Switch customer screen to active (in case we are in receipt view)
    document.getElementById("screen-customer").classList.add("active-screen");
    document.getElementById("screen-receipt").classList.remove("active-screen");
    
    // Show viewfinder overlay
    scannerOverlay.classList.remove("hidden");
    addConsoleLog(`Scanning QR Code for SKU: ${product.sku}...`, "info");
    
    // Complete scanning simulation after 1.1s
    setTimeout(() => {
        scannerOverlay.classList.add("hidden");
        playScannerBeep();
        
        addConsoleLog(`[Appwrite DB] Document Read: products.sku === '${product.sku}'`, "success");
        addConsoleLog(`[Appwrite Function] Invoking calculateBill() for local checkout cart`, "info");
        
        addToCart(product);
    }, 1100);
}

// ── Cart Actions ──
function addToCart(product) {
    const existingIndex = cart.findIndex(item => item.product.id === product.id);
    
    if (existingIndex > -1) {
        // Check if quantity exceeds stock limit
        if (cart[existingIndex].qty < product.stock) {
            cart[existingIndex].qty += 1;
        } else {
            addConsoleLog(`[Stock Alert] Cannot scan more items of '${product.name}'. Stock limit reached!`, "text-rose");
        }
    } else {
        cart.push({ product: product, qty: 1 });
    }
    
    recalculateBill();
}

function changeQty(index, delta) {
    const item = cart[index];
    if (!item) return;
    
    const newQty = item.qty + delta;
    if (newQty <= 0) {
        cart.splice(index, 1);
        addConsoleLog(`Item removed from shopping basket.`, "muted");
    } else if (newQty <= item.product.stock) {
        item.qty = newQty;
    } else {
        addConsoleLog(`Cannot add. Only ${item.product.stock} items left in stock.`, "text-rose");
    }
    recalculateBill();
}

function clearCart() {
    cart = [];
    recalculateBill();
    addConsoleLog("Cart emptied.", "muted");
}

// ── Calculate dynamic totals ──
function recalculateBill() {
    const emptyView = document.getElementById("empty-cart-view");
    const cartListView = document.getElementById("cart-items-list-container");
    const checkoutBtn = document.getElementById("checkout-btn");
    
    if (cart.length === 0) {
        emptyView.classList.remove("hidden");
        cartListView.classList.add("hidden");
        checkoutBtn.disabled = true;
        
        document.getElementById("bill-subtotal").textContent = "₹0.00";
        document.getElementById("bill-discount").textContent = "-₹0.00";
        document.getElementById("bill-tax").textContent = "₹0.00";
        document.getElementById("bill-total").textContent = "₹0.00";
        return;
    }
    
    emptyView.classList.add("hidden");
    cartListView.classList.remove("hidden");
    checkoutBtn.disabled = false;
    
    // Render Cart tiles
    cartListView.innerHTML = "";
    
    let subtotal = 0;
    let totalDiscount = 0;
    let totalTax = 0;
    
    cart.forEach((item, index) => {
        const prod = item.product;
        const lineOriginal = prod.price * item.qty;
        const lineDiscount = lineOriginal * (prod.discount / 100);
        const lineTaxedBase = lineOriginal - lineDiscount;
        const lineTax = lineTaxedBase * (prod.tax / 100);
        const lineTotal = lineTaxedBase + lineTax;
        
        subtotal += lineOriginal;
        totalDiscount += lineDiscount;
        totalTax += lineTax;
        
        const tile = document.createElement("div");
        tile.className = "cart-item-tile";
        tile.innerHTML = `
            <div class="item-info-col">
                <span class="item-name">${prod.name}</span>
                <span class="item-price">₹${prod.price.toFixed(2)}</span>
            </div>
            <div class="item-qty-row">
                <div class="qty-btn" onclick="changeQty(${index}, -1)">-</div>
                <div class="qty-val">${item.qty}</div>
                <div class="qty-btn" onclick="changeQty(${index}, 1)">+</div>
            </div>
            <span class="item-subtotal">₹${lineTotal.toFixed(2)}</span>
        `;
        cartListView.appendChild(tile);
    });
    
    const finalTotal = subtotal - totalDiscount + totalTax;
    
    document.getElementById("bill-subtotal").textContent = `₹${subtotal.toFixed(2)}`;
    document.getElementById("bill-discount").textContent = `-₹${totalDiscount.toFixed(2)}`;
    document.getElementById("bill-tax").textContent = `₹${totalTax.toFixed(2)}`;
    document.getElementById("bill-total").textContent = `₹${finalTotal.toFixed(2)}`;
}

// ── Payment Sequence (Razorpay Overlay Mock) ──
function startCheckout() {
    if (cart.length === 0) return;
    
    const totalText = document.getElementById("bill-total").textContent;
    document.getElementById("rzp-total-amount").textContent = totalText;
    
    const rzpModal = document.getElementById("razorpay-checkout-modal");
    rzpModal.classList.remove("hidden");
    
    addConsoleLog("[Razorpay] Initializing payment deep link interface...", "info");
    addConsoleLog("[Appwrite Function] Invoking createOrder() returning order ID: 'ord_appwrite_590'", "success");
}

function cancelPayment() {
    document.getElementById("razorpay-checkout-modal").classList.add("hidden");
    addConsoleLog("[Razorpay] Checkout closed. Payment cancelled by customer.", "text-rose");
}

function completePayment(method) {
    document.getElementById("razorpay-checkout-modal").classList.add("hidden");
    
    const totalText = document.getElementById("bill-total").textContent;
    const finalVal = parseFloat(totalText.replace("₹", "").replace(/,/g, ""));
    
    addConsoleLog(`[Razorpay] Payment complete via ${method}. Txn reference: pay_9843${Math.floor(Math.random() * 1000000)}`, "success");
    addConsoleLog("[Appwrite Function] Triggering verifyPayment() server signature check...", "info");
    
    // Simulate Appwrite Functions updates
    setTimeout(() => {
        addConsoleLog("[Appwrite Function] Payment verified. Updating document orderStatus = 'completed'", "success");
        addConsoleLog("[Appwrite Function] Triggering deductStock() atomic transaction...", "info");
        
        // Deduct actual stock
        cart.forEach(item => {
            const dbProd = productsDB.find(p => p.id === item.product.id);
            if (dbProd) {
                dbProd.stock = Math.max(0, dbProd.stock - item.qty);
            }
        });
        
        // Update owner admin stats
        ownerStats.grossSales += finalVal;
        ownerStats.orders += 1;
        
        // Generate and switch to Receipt View
        showReceipt(finalVal);
        
        // Update components
        renderProductsShelf();
        renderOwnerInventory();
        updateSalesChart();
    }, 1200);
}

// ── Show Final Digital Receipt ──
function showReceipt(amountPaid) {
    const receiptScreen = document.getElementById("screen-receipt");
    const custScreen = document.getElementById("screen-customer");
    
    custScreen.classList.remove("active-screen");
    receiptScreen.classList.add("active-screen");
    
    // Populate Receipt Details
    const now = new Date();
    const dateStr = now.toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' }) + " " + now.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
    document.getElementById("receipt-date-field").textContent = dateStr;
    document.getElementById("receipt-id-field").textContent = `TXN-APPWRITE-${Math.floor(Math.random() * 1000000000)}`;
    
    const itemsList = document.getElementById("receipt-items-list");
    itemsList.innerHTML = "";
    
    let subtotal = 0;
    let discount = 0;
    let tax = 0;
    
    cart.forEach(item => {
        const prod = item.product;
        const lineOrig = prod.price * item.qty;
        const lineDisc = lineOrig * (prod.discount / 100);
        const lineTaxed = lineOrig - lineDisc;
        const lineTax = lineTaxed * (prod.tax / 100);
        const lineTotal = lineTaxed + lineTax;
        
        subtotal += lineOrig;
        discount += lineDisc;
        tax += lineTax;
        
        const row = document.createElement("div");
        row.className = "receipt-item-row";
        row.innerHTML = `
            <span class="receipt-item-lbl">${prod.name} x${item.qty}</span>
            <span class="receipt-item-val">₹${lineTotal.toFixed(2)}</span>
        `;
        itemsList.appendChild(row);
    });
    
    document.getElementById("receipt-subtotal").textContent = `₹${subtotal.toFixed(2)}`;
    document.getElementById("receipt-discount").textContent = `-₹${discount.toFixed(2)}`;
    document.getElementById("receipt-tax").textContent = `₹${tax.toFixed(2)}`;
    document.getElementById("receipt-total").textContent = `₹${amountPaid.toFixed(2)}`;
    
    addConsoleLog("[Appwrite Function] PDF receipt generated and stored in Appwrite Bucket: 'receipts'", "success");
}

function backToCart() {
    cart = [];
    recalculateBill();
    
    document.getElementById("screen-receipt").classList.remove("active-screen");
    document.getElementById("screen-customer").classList.add("active-screen");
}

// ── Redraw/Update SVG Sales Chart based on purchases ──
function updateSalesChart() {
    const chartSVG = document.getElementById("sales-svg-chart");
    if (!chartSVG) return;
    
    // Generate a slightly different layout of path nodes based on grossSales
    const p1 = 65;
    const p2 = 60 - Math.min(20, ownerStats.orders * 2.5);
    const p3 = 68;
    const p4 = 40 - Math.min(15, ownerStats.orders * 1.5);
    const p5 = 25 - Math.min(10, ownerStats.orders * 1.0);
    const p6 = Math.max(5, 20 - (ownerStats.grossSales - 4890) / 250);
    
    // Re-inject the path details
    chartSVG.innerHTML = `
        <defs>
            <linearGradient id="chart-glow" x1="0" y1="0" x2="0" y2="1">
                <stop offset="0%" stop-color="#4F46E5" stop-opacity="0.4"/>
                <stop offset="100%" stop-color="#4F46E5" stop-opacity="0.0"/>
            </linearGradient>
        </defs>
        <path d="M 0,65 Q 40,${p2} 80,${p3} T 120,${p4} T 160,${p5} T 200,${p6} L 200,80 L 0,80 Z" fill="url(#chart-glow)"/>
        <path d="M 0,65 Q 40,${p2} 80,${p3} T 120,${p4} T 160,${p5} T 200,${p6}" fill="none" stroke="#7C3AED" stroke-width="2.5" stroke-linecap="round"/>
        <circle cx="200" cy="${p6}" r="3.5" fill="#10B981"/>
        <circle cx="160" cy="${p5}" r="2.5" fill="#7C3AED"/>
    `;
    addConsoleLog("[Dashboard] Redrawing Sales revenue charts dynamically.", "muted");
}

// ── Owner Form Submit Handler (Adding new products) ──
document.getElementById("owner-add-product-form").addEventListener("submit", function(e) {
    e.preventDefault();
    
    const nameInput = document.getElementById("new-prod-name");
    const priceInput = document.getElementById("new-prod-price");
    const stockInput = document.getElementById("new-prod-stock");
    const discountInput = document.getElementById("new-prod-discount");
    const taxSelect = document.getElementById("new-prod-tax");
    
    const newProduct = {
        id: `prod_${productsDB.length + 1}`,
        name: nameInput.value,
        sku: nameInput.value.substring(0, 3).toUpperCase() + "-" + Math.floor(100 + Math.random() * 900),
        price: parseFloat(priceInput.value),
        discount: parseInt(discountInput.value) || 0,
        tax: parseInt(taxSelect.value),
        stock: parseInt(stockInput.value),
        // Pseudo-random pattern for QR
        qrPattern: Array.from({length: 25}, () => Math.random() > 0.55 ? 1 : 0)
    };
    
    productsDB.push(newProduct);
    
    // Logs operation
    addConsoleLog(`[Appwrite DB] Document Created in collections.products: '${newProduct.name}'`, "success");
    addConsoleLog(`[Appwrite Function] Triggering createProductQr() for SKU: ${newProduct.sku}`, "info");
    
    setTimeout(() => {
        addConsoleLog(`[Appwrite Storage] Generated QR Code PNG uploaded to bucket: 'qr-images'`, "success");
        addConsoleLog(`[Appwrite DB] Updated product.qrCodeUrl document attribute`, "success");
        
        // Re-render
        renderProductsShelf();
        renderOwnerInventory();
        
        // Reset form
        nameInput.value = "";
        priceInput.value = "";
        stockInput.value = "";
        discountInput.value = "0";
        taxSelect.value = "18";
    }, 1000);
});

// ── FAQ Accordion Event Listeners ──
document.querySelectorAll(".faq-question").forEach(question => {
    question.addEventListener("click", () => {
        const item = question.parentNode;
        const answer = item.querySelector(".faq-answer");
        
        if (item.classList.contains("active")) {
            answer.style.maxHeight = null;
            item.classList.remove("active");
        } else {
            // Close other items
            document.querySelectorAll(".faq-item").forEach(otherItem => {
                if (otherItem !== item && otherItem.classList.contains("active")) {
                    otherItem.querySelector(".faq-answer").style.maxHeight = null;
                    otherItem.classList.remove("active");
                }
            });
            
            // Open current item
            answer.style.maxHeight = answer.scrollHeight + "px";
            item.classList.add("active");
        }
    });
});

// ── On Document Ready ──
window.addEventListener("DOMContentLoaded", () => {
    startClock();
    renderProductsShelf();
    renderOwnerInventory();
    addConsoleLog("Initial store details retrieved from Appwrite Database.", "success");
});
