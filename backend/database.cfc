<cfcomponent>
    <cffunction name="init" access="public" returntype="any">
        <cfset variables.dbPath = expandPath("./team_directory.db")>
        <cfset ensureDatabaseExists()>
        <cfreturn this>
    </cffunction>
    
    <cffunction name="ensureDatabaseExists" access="private" returntype="void">
        <cfset var dbExists = fileExists(variables.dbPath)>
        
        <cfif not dbExists>
            <cfset createDatabase()>
        </cfif>
    </cffunction>
    
    <cffunction name="createDatabase" access="private" returntype="void">
        <cfset var sqlScript = "">
        <cffile action="read" file="#expandPath('../database/create_database.sql')#" variable="sqlScript">
        
        <cfset var queries = listToArray(sqlScript, ";")>
        <cfset var conn = getConnection()>
        
        <cftry>
            <cftransaction>
                <cfloop array="#queries#" index="queryText">
                    <cfif trim(queryText) neq "">
                        <cfquery datasource="#conn#">
                            #preserveSingleQuotes(queryText)#
                        </cfquery>
                    </cfif>
                </cfloop>
            </cftransaction>
            <cfcatch type="any">
                <cfthrow message="Database creation failed: #cfcatch.message#">
            </cfcatch>
        </cftry>
    </cffunction>
    
    <cffunction name="getConnection" access="public" returntype="struct">
        <cfset var conn = {
            "driver": "SQLite",
            "database": variables.dbPath,
            "class": "org.sqlite.JDBC",
            "connectionString": "jdbc:sqlite:#variables.dbPath#",
            "custom": {
                "useUnicode": "true",
                "characterEncoding": "UTF-8"
            }
        }>
        <cfreturn conn>
    </cffunction>
    
    <cffunction name="getDatasource" access="public" returntype="string">
        <cfset var conn = getConnection()>
        <cfset var dsName = "team_directory_ds_#hash(conn.database)#">
        
        <!--- Create datasource if it doesn't exist --->
        <cfif not datasourceExists(dsName)>
            <cfadmin 
                action="updateDatasource"
                type="server"
                password="your_admin_password"
                name="#dsName#"
                driver="#conn.driver#"
                class="#conn.class#"
                database="#conn.database#"
                custom="#conn.custom#">
        </cfif>
        
        <cfreturn dsName>
    </cffunction>
    
    <cffunction name="datasourceExists" access="private" returntype="boolean">
        <cfargument name="dsName" type="string" required="true">
        
        <cftry>
            <cfquery name="qTest" datasource="#arguments.dsName#" maxrows="1">
                SELECT 1
            </cfquery>
            <cfreturn true>
            <cfcatch type="database">
                <cfreturn false>
            </cfcatch>
        </cftry>
    </cffunction>
    
    <cffunction name="closeConnection" access="public" returntype="void">
        <!--- SQLite doesn't require explicit connection closing --->
    </cffunction>
</cfcomponent>