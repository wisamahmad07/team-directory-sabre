import React, { useState, useEffect } from "react";
import {
  Card,
  CardContent,
  Typography,
  Grid,
  Box,
  TextField,
  InputAdornment,
  FormControl,
  InputLabel,
  Select,
  MenuItem,
  Chip,
  Avatar,
  IconButton,
  CircularProgress,
  Alert,
  Paper,
} from "@mui/material";
import {
  Search as SearchIcon,
  Business as BusinessIcon,
  Work as WorkIcon,
  Email as EmailIcon,
  Phone as PhoneIcon,
  Person as PersonIcon,
  FilterList as FilterListIcon,
} from "@mui/icons-material";
import { format } from "date-fns";
import { employeeService } from "../services/api";

const EmployeeList = () => {
  const [employees, setEmployees] = useState([]);
  const [filteredEmployees, setFilteredEmployees] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [searchTerm, setSearchTerm] = useState("");
  const [departments, setDepartments] = useState([]);
  const [roles, setRoles] = useState([]);
  const [selectedDepartment, setSelectedDepartment] = useState("");
  const [selectedRole, setSelectedRole] = useState("");

  // Fetch initial data
  useEffect(() => {
    fetchData();
  }, []);

  // Filter employees when search or filters change
  useEffect(() => {
    filterEmployees();
  }, [employees, searchTerm, selectedDepartment, selectedRole]);

  const fetchData = async () => {
    try {
      setLoading(true);
      setError(null);

      // Fetch employees
      const employeesResponse = await employeeService.getAll();
      if (employeesResponse.success) {
        setEmployees(employeesResponse.data);
        setFilteredEmployees(employeesResponse.data);
      }

      // Fetch departments for filter
      const deptResponse = await employeeService.getDepartments();
      if (deptResponse.success) {
        setDepartments(deptResponse.data);
      }

      // Fetch roles for filter
      const rolesResponse = await employeeService.getRoles();
      if (rolesResponse.success) {
        setRoles(rolesResponse.data);
      }
    } catch (err) {
      setError(
        "Failed to fetch data. Please check if the ColdFusion server is running."
      );
      console.error("Fetch error:", err);
    } finally {
      setLoading(false);
    }
  };

  const filterEmployees = () => {
    let filtered = [...employees];

    // Apply search filter
    if (searchTerm) {
      const term = searchTerm.toLowerCase();
      filtered = filtered.filter(
        (emp) =>
          emp.firstName.toLowerCase().includes(term) ||
          emp.lastName.toLowerCase().includes(term) ||
          emp.role.toLowerCase().includes(term) ||
          emp.department?.toLowerCase().includes(term)
      );
    }

    // Apply department filter
    if (selectedDepartment) {
      filtered = filtered.filter(
        (emp) => emp.department === selectedDepartment
      );
    }

    // Apply role filter
    if (selectedRole) {
      filtered = filtered.filter((emp) => emp.role === selectedRole);
    }

    setFilteredEmployees(filtered);
  };

  const handleSearchChange = (event) => {
    setSearchTerm(event.target.value);
  };

  const handleDepartmentChange = (event) => {
    setSelectedDepartment(event.target.value);
  };

  const handleRoleChange = (event) => {
    setSelectedRole(event.target.value);
  };

  const clearFilters = () => {
    setSearchTerm("");
    setSelectedDepartment("");
    setSelectedRole("");
  };

  const getAvatarColor = (name) => {
    const colors = [
      "#2196f3",
      "#4caf50",
      "#ff9800",
      "#f44336",
      "#9c27b0",
      "#3f51b5",
      "#00bcd4",
      "#8bc34a",
    ];
    const index = name.charCodeAt(0) % colors.length;
    return colors[index];
  };

  if (loading) {
    return (
      <Box
        display="flex"
        justifyContent="center"
        alignItems="center"
        minHeight="400px"
      >
        <CircularProgress />
        <Typography variant="body1" ml={2}>
          Loading team directory from ColdFusion API...
        </Typography>
      </Box>
    );
  }

  if (error) {
    return (
      <Alert severity="error" sx={{ mt: 2 }}>
        {error}
        <Box mt={1}>
          <Typography variant="body2">
            Make sure:
            <ul>
              <li>ColdFusion server is running on port 8500</li>
              <li>SQLite JDBC driver is installed</li>
              <li>Database file exists at backend/team_directory.db</li>
            </ul>
          </Typography>
        </Box>
      </Alert>
    );
  }

  return (
    <Box sx={{ p: 3 }}>
      {/* Header */}
      <Paper
        elevation={0}
        sx={{ p: 3, mb: 3, bgcolor: "primary.main", color: "white" }}
      >
        <Typography variant="h4" gutterBottom>
          Sabre Team Directory
        </Typography>
        <Typography variant="body1">
          Connecting ColdFusion backend with React frontend
        </Typography>
      </Paper>

      {/* Search and Filters */}
      <Paper elevation={2} sx={{ p: 3, mb: 3 }}>
        <Grid container spacing={2} alignItems="center">
          <Grid item xs={12} md={4}>
            <TextField
              fullWidth
              variant="outlined"
              placeholder="Search by name, role, or department..."
              value={searchTerm}
              onChange={handleSearchChange}
              InputProps={{
                startAdornment: (
                  <InputAdornment position="start">
                    <SearchIcon />
                  </InputAdornment>
                ),
              }}
            />
          </Grid>

          <Grid item xs={12} md={3}>
            <FormControl fullWidth variant="outlined">
              <InputLabel>Department</InputLabel>
              <Select
                value={selectedDepartment}
                onChange={handleDepartmentChange}
                label="Department"
                startAdornment={
                  <InputAdornment position="start">
                    <BusinessIcon />
                  </InputAdornment>
                }
              >
                <MenuItem value="">All Departments</MenuItem>
                {departments.map((dept) => (
                  <MenuItem key={dept} value={dept}>
                    {dept}
                  </MenuItem>
                ))}
              </Select>
            </FormControl>
          </Grid>

          <Grid item xs={12} md={3}>
            <FormControl fullWidth variant="outlined">
              <InputLabel>Role</InputLabel>
              <Select
                value={selectedRole}
                onChange={handleRoleChange}
                label="Role"
                startAdornment={
                  <InputAdornment position="start">
                    <WorkIcon />
                  </InputAdornment>
                }
              >
                <MenuItem value="">All Roles</MenuItem>
                {roles.map((role) => (
                  <MenuItem key={role} value={role}>
                    {role}
                  </MenuItem>
                ))}
              </Select>
            </FormControl>
          </Grid>

          <Grid item xs={12} md={2}>
            <Box display="flex" justifyContent="space-between">
              <Chip
                label={`${filteredEmployees.length} employees`}
                color="primary"
                variant="outlined"
              />
              {(searchTerm || selectedDepartment || selectedRole) && (
                <IconButton onClick={clearFilters} size="small">
                  <FilterListIcon />
                </IconButton>
              )}
            </Box>
          </Grid>
        </Grid>
      </Paper>

      {/* Employee Cards */}
      {filteredEmployees.length === 0 ? (
        <Paper elevation={1} sx={{ p: 4, textAlign: "center" }}>
          <Typography variant="h6" color="textSecondary">
            No employees found matching your criteria
          </Typography>
        </Paper>
      ) : (
        <Grid container spacing={3}>
          {filteredEmployees.map((employee) => (
            <Grid item xs={12} sm={6} md={4} key={employee.id}>
              <Card
                elevation={2}
                sx={{
                  height: "100%",
                  transition: "0.3s",
                  "&:hover": { transform: "translateY(-4px)" },
                }}
              >
                <CardContent>
                  <Box display="flex" alignItems="center" mb={2}>
                    <Avatar
                      sx={{
                        bgcolor: getAvatarColor(employee.firstName),
                        width: 56,
                        height: 56,
                        mr: 2,
                      }}
                    >
                      {employee.firstName.charAt(0)}
                      {employee.lastName.charAt(0)}
                    </Avatar>
                    <Box>
                      <Typography variant="h6">
                        {employee.firstName} {employee.lastName}
                      </Typography>
                      <Typography variant="body2" color="textSecondary">
                        ID: {employee.id}
                      </Typography>
                    </Box>
                  </Box>

                  <Box mb={2}>
                    <Chip
                      icon={<WorkIcon />}
                      label={employee.role}
                      size="small"
                      color="primary"
                      variant="outlined"
                      sx={{ mr: 1, mb: 1 }}
                    />
                    <Chip
                      icon={<BusinessIcon />}
                      label={employee.department || "No Department"}
                      size="small"
                      color="secondary"
                      variant="outlined"
                    />
                  </Box>

                  <Box sx={{ mb: 2 }}>
                    <Box display="flex" alignItems="center" mb={1}>
                      <EmailIcon
                        fontSize="small"
                        sx={{ mr: 1, color: "text.secondary" }}
                      />
                      <Typography variant="body2">
                        {employee.email || "No email"}
                      </Typography>
                    </Box>

                    <Box display="flex" alignItems="center" mb={1}>
                      <PhoneIcon
                        fontSize="small"
                        sx={{ mr: 1, color: "text.secondary" }}
                      />
                      <Typography variant="body2">
                        {employee.phone || "No phone"}
                      </Typography>
                    </Box>

                    <Box display="flex" alignItems="center">
                      <PersonIcon
                        fontSize="small"
                        sx={{ mr: 1, color: "text.secondary" }}
                      />
                      <Typography variant="caption" color="textSecondary">
                        Hired: {format(new Date(employee.hireDate), "MMM yyyy")}
                        {employee.hireYear &&
                          ` (${
                            new Date().getFullYear() - employee.hireYear
                          } years)`}
                      </Typography>
                    </Box>
                  </Box>

                  <Box
                    display="flex"
                    justifyContent="space-between"
                    alignItems="center"
                  >
                    <Chip
                      label={employee.isActive ? "Active" : "Inactive"}
                      size="small"
                      color={employee.isActive ? "success" : "error"}
                      variant="outlined"
                    />
                    <Typography variant="caption" color="textSecondary">
                      Data from ColdFusion API
                    </Typography>
                  </Box>
                </CardContent>
              </Card>
            </Grid>
          ))}
        </Grid>
      )}

      {/* API Information */}
      <Paper elevation={1} sx={{ p: 2, mt: 4, bgcolor: "grey.50" }}>
        <Typography variant="body2" color="textSecondary" align="center">
          Data fetched from: {API_BASE_URL}/employees.cfc
          <br />
          ColdFusion version: REST API with CORS enabled
        </Typography>
      </Paper>
    </Box>
  );
};

export default EmployeeList;
