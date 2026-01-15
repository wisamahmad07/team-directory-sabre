import axios from "axios";

// Configure API base URL
const API_BASE_URL = "http://localhost:8500/backend/api";

const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    "Content-Type": "application/json",
    Accept: "application/json",
  },
});

// API service for employees
export const employeeService = {
  // Get all employees with optional filters
  getAll: async (filters = {}) => {
    try {
      const params = new URLSearchParams();

      if (filters.search) params.append("search", filters.search);
      if (filters.department) params.append("department", filters.department);
      if (filters.role) params.append("role", filters.role);

      const response = await api.get(
        `/employees.cfc?method=getAll&${params.toString()}`
      );
      return response.data;
    } catch (error) {
      console.error("Error fetching employees:", error);
      throw error;
    }
  },

  // Get employee by ID
  getById: async (id) => {
    try {
      const response = await api.get(`/employees.cfc?method=getById&id=${id}`);
      return response.data;
    } catch (error) {
      console.error("Error fetching employee:", error);
      throw error;
    }
  },

  // Get departments list
  getDepartments: async () => {
    try {
      const response = await api.get("/employees.cfc?method=getDepartments");
      return response.data;
    } catch (error) {
      console.error("Error fetching departments:", error);
      throw error;
    }
  },

  // Get roles list
  getRoles: async () => {
    try {
      const response = await api.get("/employees.cfc?method=getRoles");
      return response.data;
    } catch (error) {
      console.error("Error fetching roles:", error);
      throw error;
    }
  },
};

// Alternative simple API endpoint
export const simpleEmployeeService = {
  getAll: async (filters = {}) => {
    try {
      const params = new URLSearchParams();

      if (filters.search) params.append("search", filters.search);
      if (filters.department) params.append("department", filters.department);
      if (filters.role) params.append("role", filters.role);

      const response = await axios.get(
        `${API_BASE_URL}/simple.cfc?method=getEmployees&${params.toString()}`
      );
      return response.data;
    } catch (error) {
      console.error("Error fetching employees:", error);
      throw error;
    }
  },
};
