import React from "react";
import { ThemeProvider, createTheme } from "@mui/material/styles";
import CssBaseline from "@mui/material/CssBaseline";
import Container from "@mui/material/Container";
import EmployeeList from "./components/EmployeeList";
import AppBar from "@mui/material/AppBar";
import Toolbar from "@mui/material/Toolbar";
import Typography from "@mui/material/Typography";
import ColdfusionIcon from "@mui/icons-material/Storage";
import ReactIcon from "@mui/icons-material/Code";

const theme = createTheme({
  palette: {
    primary: {
      main: "#0056a6", // Sabre blue
    },
    secondary: {
      main: "#ff6b35", // Sabre orange
    },
    background: {
      default: "#f5f7fa",
    },
  },
  typography: {
    fontFamily: '"Roboto", "Helvetica", "Arial", sans-serif',
    h4: {
      fontWeight: 600,
    },
  },
  components: {
    MuiCard: {
      styleOverrides: {
        root: {
          borderRadius: 12,
        },
      },
    },
  },
});

function App() {
  return (
    <ThemeProvider theme={theme}>
      <CssBaseline />

      <AppBar position="static" elevation={1}>
        <Toolbar>
          <ColdfusionIcon sx={{ mr: 2 }} />
          <ReactIcon sx={{ mr: 1 }} />
          <Typography variant="h6" component="div" sx={{ flexGrow: 1 }}>
            Sabre Intern Project: ColdFusion + React Team Directory
          </Typography>
          <Typography variant="caption">
            Bridging Legacy Backend with Modern Frontend
          </Typography>
        </Toolbar>
      </AppBar>

      <Container maxWidth="xl" sx={{ mt: 4, mb: 4 }}>
        <EmployeeList />
      </Container>

      <footer
        style={{
          backgroundColor: "#0056a6",
          color: "white",
          padding: "20px",
          textAlign: "center",
          marginTop: "40px",
        }}
      >
        <Typography variant="body2">
          Sabre Intern Technical Assessment • ColdFusion REST API + React
          Frontend
        </Typography>
        <Typography
          variant="caption"
          display="block"
          sx={{ mt: 1, opacity: 0.8 }}
        >
          Demonstrating modern React patterns with useEffect, useState, and API
          integration
        </Typography>
      </footer>
    </ThemeProvider>
  );
}

export default App;
