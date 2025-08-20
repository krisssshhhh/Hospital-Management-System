package com.hms.listener;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.ServletContext;

import java.sql.SQLException;

import com.hms.util.DBConnection;

public class AppContextListener implements ServletContextListener {
    @Override
    public void contextInitialized(ServletContextEvent sce) {
        ServletContext ctx = sce.getServletContext();
        // Initialize DB config into static holder
        String url = ctx.getInitParameter("db.url");
        String user = ctx.getInitParameter("db.user");
        String pass = ctx.getInitParameter("db.password");
        DBConnection.configure(url, user, pass);
        ctx.log("AppContextListener: Database parameters configured.");
    }

    @Override
public void contextDestroyed(ServletContextEvent sce) {
    // Nothing to do since we always open/close per DAO call
}
}
