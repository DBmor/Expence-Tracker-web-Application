package com.expense.model;

import java.math.BigDecimal;
import java.sql.Date;

public class Budget {
    private int id;
    private int userId;
    private int categoryId;
    private BigDecimal budgetLimit;
    private BigDecimal spentAmount;
    private Date startDate;
    private Date endDate;
    private String categoryName;
    private String icon;
    private String color;

    public Budget() {}

    public int getProgressPercent() {
        if (budgetLimit == null || budgetLimit.compareTo(BigDecimal.ZERO) == 0) return 0;
        return spentAmount.multiply(new BigDecimal(100))
                          .divide(budgetLimit, 0, BigDecimal.ROUND_HALF_UP)
                          .intValue();
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public int getCategoryId() { return categoryId; }
    public void setCategoryId(int categoryId) { this.categoryId = categoryId; }

    public BigDecimal getBudgetLimit() { return budgetLimit; }
    public void setBudgetLimit(BigDecimal budgetLimit) { this.budgetLimit = budgetLimit; }

    public BigDecimal getSpentAmount() { return spentAmount; }
    public void setSpentAmount(BigDecimal spentAmount) { this.spentAmount = spentAmount; }

    public Date getStartDate() { return startDate; }
    public void setStartDate(Date startDate) { this.startDate = startDate; }

    public Date getEndDate() { return endDate; }
    public void setEndDate(Date endDate) { this.endDate = endDate; }

    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }

    public String getIcon() { return icon; }
    public void setIcon(String icon) { this.icon = icon; }

    public String getColor() { return color; }
    public void setColor(String color) { this.color = color; }
}
