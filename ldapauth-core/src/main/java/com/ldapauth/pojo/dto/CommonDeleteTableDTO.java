package com.ldapauth.pojo.dto;




import com.ldapauth.pojo.dto.action.TableBodyDTO;

import java.io.Serializable;
import java.util.List;

public class CommonDeleteTableDTO implements Serializable {

    /**
     * 需要操作的表名称
     */
    String tableName;
    /**
     * 条件多谢
     */
    List<TableBodyDTO> wheres;

    public String getTableName() {
        return tableName;
    }

    public void setTableName(String tableName) {
        this.tableName = tableName;
    }

    public List<TableBodyDTO> getWheres() {
        return wheres;
    }

    public void setWheres(List<TableBodyDTO> wheres) {
        this.wheres = wheres;
    }
}
