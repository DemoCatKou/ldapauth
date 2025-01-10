package com.ldapauth.pojo.dto;

import com.ldapauth.pojo.dto.action.TableBodyDTO;

import java.io.Serializable;
import java.util.List;

public class CommonInsertTableDTO implements Serializable {

    /**
     * 需要操作的表名称
     */
    String tableName;

    /**
     * 插入的实体对象
     */
    List<TableBodyDTO> body;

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
}
