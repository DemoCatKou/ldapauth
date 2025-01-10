package com.ldapauth.pojo.dto.action;

import java.io.Serializable;

public class TableBodyDTO implements Serializable {

    /**
     * 需要操作的表名称
     */
    String columnName;
    /**
     * 需要操作的表名称
     */
    String columnValue;


    public String getColumnName() {
        return columnName;
    }

    public void setColumnName(String columnName) {
        this.columnName = columnName;
    }

    public String getColumnValue() {
        return columnValue;
    }

    public void setColumnValue(String columnValue) {
        this.columnValue = columnValue;
    }
}
