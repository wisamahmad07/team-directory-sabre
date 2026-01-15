<cfcomponent rest="true" restpath="/employees">
    
    <!--- Include database component --->
    <cfset variables.db = createObject("component", "../database").init()>
    <cfset variables.ds = variables.db.getDatasource()>
    
    <!--- GET: Retrieve all employees with optional search --->
    <cffunction name="getAll" 
                access="remote" 
                httpmethod="GET" 
                returntype="struct" 
                produces="application/json"
                restpath=""
                hint="Get all employees with optional search filter">
        
        <cfargument name="search" 
                   type="string" 
                   required="false" 
                   default="" 
                   restargsource="Query"
                   hint="Search term for first name, last name, or role">
        
        <cfargument name="department" 
                   type="string" 
                   required="false" 
                   default="" 
                   restargsource="Query"
                   hint="Filter by department">
        
        <cfargument name="role" 
                   type="string" 
                   required="false" 
                   default="" 
                   restargsource="Query"
                   hint="Filter by role">
        
        <cfset var response = {
            "success": true,
            "data": [],
            "count": 0,
            "timestamp": now()
        }>
        
        <cftry>
            <cfquery name="qEmployees" datasource="#variables.ds#">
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
                
                <!--- Search filter --->
                <cfif len(trim(arguments.search))>
                    AND (
                        FirstName LIKE <cfqueryparam value="%#arguments.search#%" cfsqltype="CF_SQL_VARCHAR">
                        OR LastName LIKE <cfqueryparam value="%#arguments.search#%" cfsqltype="CF_SQL_VARCHAR">
                        OR Role LIKE <cfqueryparam value="%#arguments.search#%" cfsqltype="CF_SQL_VARCHAR">
                        OR Department LIKE <cfqueryparam value="%#arguments.search#%" cfsqltype="CF_SQL_VARCHAR">
                    )
                </cfif>
                
                <!--- Department filter --->
                <cfif len(trim(arguments.department))>
                    AND Department = <cfqueryparam value="#arguments.department#" cfsqltype="CF_SQL_VARCHAR">
                </cfif>
                
                <!--- Role filter --->
                <cfif len(trim(arguments.role))>
                    AND Role = <cfqueryparam value="#arguments.role#" cfsqltype="CF_SQL_VARCHAR">
                </cfif>
                
                ORDER BY LastName, FirstName
            </cfquery>
            
            <!--- Convert query to array of structs --->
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
                    "hireYear": year(HireDate),
                    "isActive": IsActive eq 1
                }>
                <cfset arrayAppend(employees, employee)>
            </cfloop>
            
            <cfset response.data = employees>
            <cfset response.count = arrayLen(employees)>
            
            <cfcatch type="any">
                <cfset response.success = false>
                <cfset response.error = cfcatch.message>
                <cfset response.data = []>
                <cfset response.count = 0>
                
                <cfheader statuscode="500" statustext="Database Error">
            </cfcatch>
        </cftry>
        
        <cfreturn response>
    </cffunction>
    
    <!--- GET: Retrieve employee by ID --->
    <cffunction name="getById" 
                access="remote" 
                httpmethod="GET" 
                returntype="struct" 
                produces="application/json"
                restpath="{id}"
                hint="Get employee by ID">
        
        <cfargument name="id" 
                   type="numeric" 
                   required="true" 
                   restargsource="Path"
                   hint="Employee ID">
        
        <cfset var response = {
            "success": true,
            "data": {},
            "timestamp": now()
        }>
        
        <cftry>
            <cfquery name="qEmployee" datasource="#variables.ds#">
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
                <cfheader statuscode="404" statustext="Not Found">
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
                    "hireYear": year(qEmployee.HireDate),
                    "isActive": qEmployee.IsActive eq 1
                }>
            </cfif>
            
            <cfcatch type="any">
                <cfset response.success = false>
                <cfset response.error = cfcatch.message>
                <cfheader statuscode="500" statustext="Database Error">
            </cfcatch>
        </cftry>
        
        <cfreturn response>
    </cffunction>
    
    <!--- GET: Get departments for filter --->
    <cffunction name="getDepartments" 
                access="remote" 
                httpmethod="GET" 
                returntype="struct" 
                produces="application/json"
                restpath="/departments"
                hint="Get unique departments list">
        
        <cfset var response = {
            "success": true,
            "data": [],
            "timestamp": now()
        }>
        
        <cftry>
            <cfquery name="qDepts" datasource="#variables.ds#">
                SELECT DISTINCT Department
                FROM Employees
                WHERE Department IS NOT NULL
                AND Department != ''
                AND IsActive = 1
                ORDER BY Department
            </cfquery>
            
            <cfset response.data = valueList(qDepts.Department)>
            
            <cfcatch type="any">
                <cfset response.success = false>
                <cfset response.error = cfcatch.message>
                <cfheader statuscode="500" statustext="Database Error">
            </cfcatch>
        </cftry>
        
        <cfreturn response>
    </cffunction>
    
    <!--- GET: Get roles for filter --->
    <cffunction name="getRoles" 
                access="remote" 
                httpmethod="GET" 
                returntype="struct" 
                produces="application/json"
                restpath="/roles"
                hint="Get unique roles list">
        
        <cfset var response = {
            "success": true,
            "data": [],
            "timestamp": now()
        }>
        
        <cftry>
            <cfquery name="qRoles" datasource="#variables.ds#">
                SELECT DISTINCT Role
                FROM Employees
                WHERE Role IS NOT NULL
                AND Role != ''
                AND IsActive = 1
                ORDER BY Role
            </cfquery>
            
            <cfset response.data = valueList(qRoles.Role)>
            
            <cfcatch type="any">
                <cfset response.success = false>
                <cfset response.error = cfcatch.message>
                <cfheader statuscode="500" statustext="Database Error">
            </cfcatch>
        </cftry>
        
        <cfreturn response>
    </cffunction>
    
    <!--- POST: Create new employee (Security example) --->
    <cffunction name="create" 
                access="remote" 
                httpmethod="POST" 
                returntype="struct" 
                produces="application/json"
                restpath=""
                hint="Create new employee">
        
        <cfargument name="firstName" 
                   type="string" 
                   required="true" 
                   restargsource="Form"
                   hint="First name">
        
        <cfargument name="lastName" 
                   type="string" 
                   required="true" 
                   restargsource="Form"
                   hint="Last name">
        
        <cfargument name="role" 
                   type="string" 
                   required="true" 
                   restargsource="Form"
                   hint="Role">
        
        <cfargument name="department" 
                   type="string" 
                   required="false" 
                   default="" 
                   restargsource="Form"
                   hint="Department">
        
        <cfargument name="email" 
                   type="string" 
                   required="false" 
                   default="" 
                   restargsource="Form"
                   hint="Email">
        
        <cfargument name="phone" 
                   type="string" 
                   required="false" 
                   default="" 
                   restargsource="Form"
                   hint="Phone">
        
        <!--- Basic validation --->
        <cfif not len(trim(arguments.firstName)) or not len(trim(arguments.lastName))>
            <cfheader statuscode="400" statustext="Bad Request">
            <cfreturn {
                "success": false,
                "message": "First name and last name are required"
            }>
        </cfif>
        
        <cfset var response = {
            "success": true,
            "message": "Employee created successfully",
            "data": {},
            "timestamp": now()
        }>
        
        <cftry>
            <cfquery name="qInsert" datasource="#variables.ds#" result="insertResult">
                INSERT INTO Employees (
                    FirstName,
                    LastName,
                    Role,
                    Department,
                    Email,
                    Phone,
                    HireDate,
                    IsActive
                ) VALUES (
                    <cfqueryparam value="#trim(arguments.firstName)#" cfsqltype="CF_SQL_VARCHAR">,
                    <cfqueryparam value="#trim(arguments.lastName)#" cfsqltype="CF_SQL_VARCHAR">,
                    <cfqueryparam value="#trim(arguments.role)#" cfsqltype="CF_SQL_VARCHAR">,
                    <cfqueryparam value="#trim(arguments.department)#" cfsqltype="CF_SQL_VARCHAR">,
                    <cfqueryparam value="#trim(arguments.email)#" cfsqltype="CF_SQL_VARCHAR">,
                    <cfqueryparam value="#trim(arguments.phone)#" cfsqltype="CF_SQL_VARCHAR">,
                    <cfqueryparam value="#now()#" cfsqltype="CF_SQL_DATE">,
                    <cfqueryparam value="1" cfsqltype="CF_SQL_INTEGER">
                )
            </cfquery>
            
            <cfset response.data.id = insertResult.generatedKey>
            
            <cfcatch type="any">
                <cfset response.success = false>
                <cfset response.message = "Failed to create employee: #cfcatch.message#">
                <cfheader statuscode="500" statustext="Database Error">
            </cfcatch>
        </cftry>
        
        <cfreturn response>
    </cffunction>
    
    <!--- Utility function for error responses --->
    <cffunction name="sendError" access="private" returntype="struct">
        <cfargument name="message" type="string" required="true">
        <cfargument name="code" type="numeric" required="false" default="400">
        
        <cfheader statuscode="#arguments.code#" statustext="Error">
        
        <cfreturn {
            "success": false,
            "message": arguments.message,
            "timestamp": now()
        }>
    </cffunction>
</cfcomponent>