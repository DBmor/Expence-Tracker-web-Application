/* ============================================================
   Fast Budget — Dashboard JS
   Charts (Chart.js) + Modal logic
   ============================================================ */

// ── Modal ─────────────────────────────────────────────────────
function openModal(type) {
    const modal     = document.getElementById('txnModal');
    const title     = document.getElementById('modalTitle');
    const txnType   = document.getElementById('txnType');
    const saveBtn   = document.getElementById('saveBtn');
    const expGroup  = document.getElementById('expenseCatGroup');
    const incGroup  = document.getElementById('incomeCatGroup');
    const expSelect = document.getElementById('expenseCatSelect');
    const incSelect = document.getElementById('incomeCatSelect');

    const actionInput = document.querySelector('input[name="action"]');
    actionInput.value = 'add';
    document.querySelector('input[name="amount"]').value = '';
    document.querySelector('input[name="description"]').value = '';

    if (type === 'income') {
        title.textContent       = 'Add Income';
        txnType.value           = 'income';
        saveBtn.textContent     = 'Save Income';
        saveBtn.className       = 'btn-save income-mode';
        expGroup.style.display  = 'none';
        incGroup.style.display  = 'block';
        expSelect.disabled      = true;
        incSelect.disabled      = false;
    } else {
        title.textContent       = 'Add Expense';
        txnType.value           = 'expense';
        saveBtn.textContent     = 'Save Expense';
        saveBtn.className       = 'btn-save expense-mode';
        expGroup.style.display  = 'block';
        incGroup.style.display  = 'none';
        expSelect.disabled      = false;
        incSelect.disabled      = true;
    }

    modal.classList.add('open');
}

function openEditModal(id, type, amount, accountId, categoryId, date, description) {
    const modal     = document.getElementById('txnModal');
    const title     = document.getElementById('modalTitle');
    const txnType   = document.getElementById('txnType');
    const saveBtn   = document.getElementById('saveBtn');
    const expGroup  = document.getElementById('expenseCatGroup');
    const incGroup  = document.getElementById('incomeCatGroup');
    const expSelect = document.getElementById('expenseCatSelect');
    const incSelect = document.getElementById('incomeCatSelect');

    const actionInput = document.querySelector('input[name="action"]');
    actionInput.value = 'edit';
    
    let idInput = document.getElementById('editTxnId');
    if (!idInput) {
        idInput = document.createElement('input');
        idInput.type = 'hidden';
        idInput.name = 'id';
        idInput.id = 'editTxnId';
        document.querySelector('.modal-form').appendChild(idInput);
    }
    idInput.value = id;

    document.querySelector('input[name="amount"]').value = amount;
    document.querySelector('select[name="accountId"]').value = accountId;
    document.querySelector('input[name="transactionDate"]').value = date;
    document.querySelector('input[name="description"]').value = description || '';

    if (type === 'income') {
        title.textContent       = 'Edit Income';
        txnType.value           = 'income';
        saveBtn.textContent     = 'Save Income';
        saveBtn.className       = 'btn-save income-mode';
        expGroup.style.display  = 'none';
        incGroup.style.display  = 'block';
        expSelect.disabled      = true;
        incSelect.disabled      = false;
        incSelect.value         = categoryId;
    } else {
        title.textContent       = 'Edit Expense';
        txnType.value           = 'expense';
        saveBtn.textContent     = 'Save Expense';
        saveBtn.className       = 'btn-save expense-mode';
        expGroup.style.display  = 'block';
        incGroup.style.display  = 'none';
        expSelect.disabled      = false;
        incSelect.disabled      = true;
        expSelect.value         = categoryId;
    }

    modal.classList.add('open');
}

function closeModal() {
    document.getElementById('txnModal').classList.remove('open');
}

// Close on overlay click
document.getElementById('txnModal').addEventListener('click', function(e) {
    if (e.target === this) closeModal();
});

// Close on Escape key
document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') closeModal();
});

// ── Charts ────────────────────────────────────────────────────
function initCharts(thisIncome, thisExpense, lastIncome, lastExpense, cLabels, cExpense, cIncome, cBalance) {

    const blue        = '#2f8bd6';
    const blueLight   = 'rgba(47,139,214,0.15)';
    const green       = '#4caf50';
    const red         = '#f44336';
    const grey        = '#e0e0e0';

    // ── Donut: This Month ──────────────────────────────────────
    const ctxThis = document.getElementById('thisMonthChart');
    if (ctxThis) {
        const hasData = thisExpense > 0 || thisIncome > 0;
        new Chart(ctxThis, {
            type: 'doughnut',
            data: {
                datasets: [{
                    data: hasData ? [thisIncome, thisExpense] : [1],
                    backgroundColor: hasData ? [green, red] : [grey],
                    borderWidth: 0,
                    hoverOffset: 4
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                cutout: '72%',
                plugins: { legend: { display: false }, tooltip: { enabled: hasData } },
                animation: { duration: 800 }
            }
        });
    }

    // ── Donut: Last Month ──────────────────────────────────────
    const ctxLast = document.getElementById('lastMonthChart');
    if (ctxLast) {
        const hasData = lastExpense > 0 || lastIncome > 0;
        new Chart(ctxLast, {
            type: 'doughnut',
            data: {
                datasets: [{
                    data: hasData ? [lastIncome, lastExpense] : [1],
                    backgroundColor: hasData ? [green, red] : [grey],
                    borderWidth: 0,
                    hoverOffset: 4
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                cutout: '72%',
                plugins: { legend: { display: false }, tooltip: { enabled: hasData } },
                animation: { duration: 800 }
            }
        });
    }

    // ── Line: Balance Over Time ────────────────────────────────
    const ctxBalance = document.getElementById('balanceChart');
    if (ctxBalance) {
        new Chart(ctxBalance, {
            type: 'line',
            data: {
                labels: cLabels && cLabels.length ? cLabels : ['No Data'],
                datasets: [{
                    label: 'Balance',
                    data: cBalance && cBalance.length ? cBalance : [0],
                    borderColor: blue,
                    backgroundColor: blueLight,
                    borderWidth: 2.5,
                    fill: true,
                    tension: 0.4,
                    pointBackgroundColor: blue,
                    pointRadius: 4,
                    pointHoverRadius: 6
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { display: false },
                    tooltip: {
                        callbacks: {
                            label: ctx => ' ' + ctx.raw.toLocaleString()
                        }
                    }
                },
                scales: {
                    y: {
                        ticks: {
                            callback: v => (v >= 1000 ? (v/1000).toFixed(0) + 'k' : v),
                            font: { size: 11 }
                        },
                        grid: { color: '#f0f0f0' }
                    },
                    x: {
                        ticks: { font: { size: 11 } },
                        grid: { display: false }
                    }
                }
            }
        });
    }

    // ── Bar: Weekly Expenses ───────────────────────────────────
    const ctxWeekly = document.getElementById('weeklyChart');
    if (ctxWeekly) {
        new Chart(ctxWeekly, {
            type: 'bar',
            data: {
                labels: cLabels && cLabels.length ? cLabels : ['No Data'],
                datasets: [
                    {
                        label: 'Expenses',
                        data: cExpense && cExpense.length ? cExpense : [0],
                        backgroundColor: red,
                        borderRadius: 6,
                        borderSkipped: false
                    },
                    {
                        label: 'Income',
                        data: cIncome && cIncome.length ? cIncome : [0],
                        backgroundColor: green,
                        borderRadius: 6,
                        borderSkipped: false
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        display: true,
                        position: 'top',
                        labels: { font: { size: 11 }, boxWidth: 12 }
                    },
                    tooltip: {
                        callbacks: {
                            label: ctx => ' ' + ctx.raw.toFixed(2)
                        }
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        ticks: {
                            callback: v => v,
                            font: { size: 11 }
                        },
                        grid: { color: '#f0f0f0' }
                    },
                    x: {
                        ticks: { font: { size: 11 } },
                        grid: { display: false }
                    }
                }
            }
        });
    }
}
