package com.ldapauth.pojo.dto;



import com.ldapauth.pojo.dto.action.TableBodyDTO;

import java.io.Serializable;
import java.util.List;

public class CommonUpdateTableDTO implements Serializable {

    /**
     * 需要操作的表名称
     */
    String tableName;

    /**
     * 更新的实体对象
     */
    List<TableBodyDTO> body;


    /**
     * 查询字段，多个拼接and查询
     */
    List<TableBodyDTO> wheres;
    public String getTableName() {
        return tableName;
    }

    public void setTableName(String tableName) {
        this.tableName = tableName;
    }

    public List<TableBodyDTO> getBody() {
        return body;
    }

    public void setBody(List<TableBodyDTO> body) {
        this.body = body;
    }

    public List<TableBodyDTO> getWheres() {
        return wheres;
    }

    public void setWheres(List<TableBodyDTO> wheres) {
        this.wheres = wheres;
    }
}
