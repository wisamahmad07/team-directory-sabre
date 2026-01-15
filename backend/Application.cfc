<cfcomponent>
    <cfset this.name = "TeamDirectoryAPI">
    <cfset this.sessionManagement = false>
    <cfset this.sessionTimeout = createTimeSpan(0, 2, 0, 0)>
    
    <!--- CORS Handling --->
    <cffunction name="onRequestStart">
        <cfif cgi.request_method eq "OPTIONS">
            <cfheader name="Access-Control-Allow-Origin" value="*">
            <cfheader name="Access-Control-Allow-Methods" value="GET,POST,PUT,DELETE,OPTIONS">
            <cfheader name="Access-Control-Allow-Headers" value="Content-Type,Authorization,X-Requested-With">
            <cfheader name="Access-Control-Max-Age" value="86400">
            <cfcontent type="application/json">
            <cfabort>
        </cfif>
        
        <!--- Set CORS headers for all requests --->
        <cfheader name="Access-Control-Allow-Origin" value="*">
        <cfheader name="Access-Control-Allow-Methods" value="GET,POST,PUT,DELETE,OPTIONS">
        <cfheader name="Access-Control-Allow-Headers" value="Content-Type,Authorization,X-Requested-With">
        
        <!--- Set JSON response header --->
        <cfcontent type="application/json; charset=utf-8">
    </cffunction>
    
    <!--- Error Handling --->
    <cffunction name="onError">
        <cfargument name="exception" required="true">
        <cfargument name="eventname" type="string" required="true">
        
        <cfset var response = {
            "success": false,
            "message": "An error occurred: #arguments.exception.message#",
            "errorCode": 500,
            "timestamp": now()
        }>
        
        <cfheader statuscode="500" statustext="Internal Server Error">
        <cfoutput>#serializeJSON(response)#</cfoutput>
    </cffunction>
</cfcomponent>