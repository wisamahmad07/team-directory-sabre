<cfcomponent>
    <!--- Initialize database --->
    <cfset variables.dbPath = expandPath("../team_directory.db")>
    
    <!--- Main endpoint --->
    <cffunction name="getEmployees" access="remote" returnformat="json">
        <cfargument name="search" type="string" default="">
        <cfargument name="department" type="string" default="">
        <cfargument name="role" type="string" default="">
        
        <!--- Set CORS headers --->
        <cfheader name="Access-Control-Allow-Origin" value="*">
        <cfheader name="Access-Control-Allow-Methods" value="GET,OPTIONS">
        <cfheader name="Access-Control-Allow-Headers" value="Content-Type">
        <cfcontent type="application/json">
        
        <cfset var response = {
            "success": true,
            "data": [],
            "count": 0,
            "timestamp": now()
        }>
        
        <cftry>
            <!--- Connect to SQLite database --->
            <cfset var conn = {
                "driver": "SQLite",
                "database": variables.dbPath,
                "class": "org.sqlite.JDBC"
            }>
            
            <!--- Use query with parameters --->
            <cfquery name="qEmployees" datasource="team_directory" result="qResult">
                SELECT 
                    ID,
                    FirstName,
                    LastName,
                    Role,
                    Department,
                    Email,
                    Phone,
                    HireDate,
                    IsActive
                FROM Employees
                WHERE 1=1
                AND IsActive = 1
                
                <cfif len(trim(arguments.search))>
                    AND (
                        FirstName LIKE <cfqueryparam value="%#arguments.search#%" cfsqltype="CF_SQL_VARCHAR">
                        OR LastName LIKE <cfqueryparam value="%#arguments.search#%" cfsqltype="CF_SQL_VARCHAR">
                        OR Role LIKE <cfqueryparam value="%#arguments.search#%" cfsqltype="CF_SQL_VARCHAR">
                    )
                </cfif>
                
                <cfif len(trim(arguments.department))>
                    AND Department = <cfqueryparam value="#arguments.department#" cfsqltype="CF_SQL_VARCHAR">
                </cfif>
                
                <cfif len(trim(arguments.role))>
                    AND Role = <cfqueryparam value="#arguments.role#" cfsqltype="CF_SQL_VARCHAR">
                </cfif>
                
                ORDER BY LastName, FirstName
            </cfquery>
            
            <!--- Convert query to array --->
            <cfset var employees = []>
            <cfloop query="qEmployees">
                <cfset var employee = {
                    "id": ID,
                    "firstName": FirstName,
                    "lastName": LastName,
                    "fullName": FirstName & " " & LastName,
                    "role": Role,
                    "department": Department,
                    "email": Email,
                    "phone": Phone,
                    "hireDate": dateFormat(HireDate, "yyyy-mm-dd"),
                    "isActive": IsActive eq 1
                }>
                <cfset arrayAppend(employees, employee)>
            </cfloop>
            
            <cfset response.data = employees>
            <cfset response.count = qEmployees.recordCount>
            
            <cfcatch type="any">
                <cfset response.success = false>
                <cfset response.error = cfcatch.message>
                <cfset response.data = []>
            </</cfcatch>
        </cftry>
        
        <cfreturn response>
    </cffunction>
    
    <!--- Get employee by ID --->
    <cffunction name="getEmployeeById" access="remote" returnformat="json">
        <cfargument name="id" type="numeric" required="true">
        
        <!--- Set CORS headers --->
        <cfheader name="Access-Control-Allow-Origin" value="*">
        <cfheader name="Access-Control-Allow-Methods" value="GET,OPTIONS">
        <cfheader name="Access-Control-Allow-Headers" value="Content-Type">
        <cfcontent type="application/json">
        
        <cfset var response = {
            "success": true,
            "data": {},
            "timestamp": now()
        }>
        
        <cftry>
            <cfquery name="qEmployee">
                SELECT 
                    ID,
                    FirstName,
                    LastName,
                    Role,
                    Department,
                    Email,
                    Phone,
                    HireDate,
                    IsActive
                FROM Employees
                WHERE ID = <cfqueryparam value="#arguments.id#" cfsqltype="CF_SQL_INTEGER">
                AND IsActive = 1
            </cfquery>
            
            <cfif qEmployee.recordCount eq 0>
                <cfset response.success = false>
                <cfset response.message = "Employee not found">
            <cfelse>
                <cfset response.data = {
                    "id": qEmployee.ID,
                    "firstName": qEmployee.FirstName,
                    "lastName": qEmployee.LastName,
                    "fullName": qEmployee.FirstName & " " & qEmployee.LastName,
                    "role": qEmployee.Role,
                    "department": qEmployee.Department,
                    "email": qEmployee.Email,
                    "phone": qEmployee.Phone,
                    "hireDate": dateFormat(qEmployee.HireDate, "yyyy-mm-dd"),
                    "isActive": qEmployee.IsActive eq 1
                }>
            </cfif>
            
            <cfcatch type="any">
                <cfset response.success = false>
                <cfset response.error = cfcatch.message>
            </cfcatch>
        </cftry>
        
        <cfreturn response>
    </cffunction>
</cfcomponent>