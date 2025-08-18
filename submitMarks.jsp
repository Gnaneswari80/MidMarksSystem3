<%@ page import="java.sql.*, java.util.*" %>
<%@ page session="true" %>

<%
    request.setCharacterEncoding("UTF-8");

    // Retrieve session variables
    String facultyId = (String) session.getAttribute("faculty_id");
    String department = (String) session.getAttribute("department");
    String sem = (String) session.getAttribute("sem");
    String year = (String) session.getAttribute("year");
    String batchYear = (String) session.getAttribute("batchYear");
    String subjectId = (String) session.getAttribute("subjectId");
    String mid = (String) session.getAttribute("mid");

    if (facultyId == null || department == null || sem == null || year == null || batchYear == null || subjectId == null || mid == null) {
        out.println("<p style='color:red;'>Session expired or missing data. Please reopen the form.</p>");
        return;
    }

    // Get Max Marks from request
    int max_1a = Integer.parseInt(request.getParameter("max_1a"));
    int max_1b = Integer.parseInt(request.getParameter("max_1b"));
    int max_2a = Integer.parseInt(request.getParameter("max_2a"));
    int max_2b = Integer.parseInt(request.getParameter("max_2b"));
    int max_3a = Integer.parseInt(request.getParameter("max_3a"));
    int max_3b = Integer.parseInt(request.getParameter("max_3b"));
    int max_4a = Integer.parseInt(request.getParameter("max_4a"));
    int max_4b = Integer.parseInt(request.getParameter("max_4b"));
    int max_5a = Integer.parseInt(request.getParameter("max_5a"));
    int max_5b = Integer.parseInt(request.getParameter("max_5b"));
    int max_6a = Integer.parseInt(request.getParameter("max_6a"));
    int max_6b = Integer.parseInt(request.getParameter("max_6b"));
    int max_ass = Integer.parseInt(request.getParameter("max_ass"));

    Connection con = null;
    PreparedStatement ps = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection("jdbc:mysql://localhost:3306/midmarks_db", "root", "");
        con.setAutoCommit(false); // Start transaction

        // Update or insert Max Marks
        PreparedStatement psCheck = con.prepareStatement(
            "SELECT COUNT(*) FROM questionmaxmarks WHERE qmmBatchyear=? AND qmmSubjectId=? AND qmmMid=? AND qmmSem=? AND qmmYear=?"
        );
        psCheck.setString(1, batchYear);
        psCheck.setString(2, subjectId);
        psCheck.setString(3, mid);
        psCheck.setString(4, sem);
        psCheck.setString(5, year);
        ResultSet rsCheck = psCheck.executeQuery();
        rsCheck.next();
        boolean exists = rsCheck.getInt(1) > 0;
        rsCheck.close();
        psCheck.close();

        if (exists) {
            ps = con.prepareStatement(
                "UPDATE questionmaxmarks SET max_1a=?, max_1b=?, max_2a=?, max_2b=?, max_3a=?, max_3b=?, max_4a=?, max_4b=?, max_5a=?, max_5b=?, max_6a=?, max_6b=?, qmmass=? " +
                "WHERE qmmBatchyear=? AND qmmSubjectId=? AND qmmMid=? AND qmmSem=? AND qmmYear=?"
            );
            ps.setInt(1, max_1a);
            ps.setInt(2, max_1b);
            ps.setInt(3, max_2a);
            ps.setInt(4, max_2b);
            ps.setInt(5, max_3a);
            ps.setInt(6, max_3b);
            ps.setInt(7, max_4a);
            ps.setInt(8, max_4b);
            ps.setInt(9, max_5a);
            ps.setInt(10, max_5b);
            ps.setInt(11, max_6a);
            ps.setInt(12, max_6b);
            ps.setInt(13, max_ass);
            ps.setString(14, batchYear);
            ps.setString(15, subjectId);
            ps.setString(16, mid);
            ps.setString(17, sem);
            ps.setString(18, year);
            ps.executeUpdate();
            ps.close();
        } else {
            ps = con.prepareStatement(
                "INSERT INTO questionmaxmarks (qmmBatchyear, qmmSubjectId, qmmMid, qmmSem, qmmYear, max_1a, max_1b, max_2a, max_2b, max_3a, max_3b, max_4a, max_4b, max_5a, max_5b, max_6a, max_6b, qmmass) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            );
            ps.setString(1, batchYear);
            ps.setString(2, subjectId);
            ps.setString(3, mid);
            ps.setString(4, sem);
            ps.setString(5, year);
            ps.setInt(6, max_1a);
            ps.setInt(7, max_1b);
            ps.setInt(8, max_2a);
            ps.setInt(9, max_2b);
            ps.setInt(10, max_3a);
            ps.setInt(11, max_3b);
            ps.setInt(12, max_4a);
            ps.setInt(13, max_4b);
            ps.setInt(14, max_5a);
            ps.setInt(15, max_5b);
            ps.setInt(16, max_6a);
            ps.setInt(17, max_6b);
            ps.setInt(18, max_ass);
            ps.executeUpdate();
            ps.close();
        }

        // Loop through student marks from request
        Enumeration<String> paramNames = request.getParameterNames();
        while (paramNames.hasMoreElements()) {
            String param = paramNames.nextElement();
            if (param.startsWith("marks_1a_")) {
                String sid = param.substring(param.lastIndexOf("_") + 1);

                int m1a = Integer.parseInt(request.getParameter("marks_1a_" + sid));
                int m1b = Integer.parseInt(request.getParameter("marks_1b_" + sid));
                int m2a = Integer.parseInt(request.getParameter("marks_2a_" + sid));
                int m2b = Integer.parseInt(request.getParameter("marks_2b_" + sid));
                int m3a = Integer.parseInt(request.getParameter("marks_3a_" + sid));
                int m3b = Integer.parseInt(request.getParameter("marks_3b_" + sid));
                int m4a = Integer.parseInt(request.getParameter("marks_4a_" + sid));
                int m4b = Integer.parseInt(request.getParameter("marks_4b_" + sid));
                int m5a = Integer.parseInt(request.getParameter("marks_5a_" + sid));
                int m5b = Integer.parseInt(request.getParameter("marks_5b_" + sid));
                int m6a = Integer.parseInt(request.getParameter("marks_6a_" + sid));
                int m6b = Integer.parseInt(request.getParameter("marks_6b_" + sid));
                int ass = Integer.parseInt(request.getParameter("ass_" + sid));
                int midmark = m1a+m1b+m2a+m2b+m3a+m3b+m4a+m4b+m5a+m5b+m6a+m6b+ass;

                // Check if record exists
                PreparedStatement psCheckMarks = con.prepareStatement(
                    "SELECT COUNT(*) FROM studentmidmarks WHERE sid=? AND sub_id=? AND student_sem=? AND student_year=? AND sbatch_year=? AND smmdepartment=? AND smmMid=?"
                );
                psCheckMarks.setString(1, sid);
                psCheckMarks.setString(2, subjectId);
                psCheckMarks.setString(3, sem);
                psCheckMarks.setString(4, year);
                psCheckMarks.setString(5, batchYear);
                psCheckMarks.setString(6, department);
                psCheckMarks.setString(7, mid);
                ResultSet rsExist = psCheckMarks.executeQuery();
                rsExist.next();
                boolean markExists = rsExist.getInt(1) > 0;
                rsExist.close();
                psCheckMarks.close();

                if (markExists) {
                    ps = con.prepareStatement(
                        "UPDATE studentmidmarks SET marks_1a=?, marks_1b=?, marks_2a=?, marks_2b=?, marks_3a=?, marks_3b=?, marks_4a=?, marks_4b=?, marks_5a=?, marks_5b=?, marks_6a=?, marks_6b=?, ass=?, midmark=? " +
                        "WHERE sid=? AND sub_id=? AND student_sem=? AND student_year=? AND sbatch_year=? AND smmdepartment=? AND smmMid=?"
                    );
                    ps.setInt(1, m1a);
                    ps.setInt(2, m1b);
                    ps.setInt(3, m2a);
                    ps.setInt(4, m2b);
                    ps.setInt(5, m3a);
                    ps.setInt(6, m3b);
                    ps.setInt(7, m4a);
                    ps.setInt(8, m4b);
                    ps.setInt(9, m5a);
                    ps.setInt(10, m5b);
                    ps.setInt(11, m6a);
                    ps.setInt(12, m6b);
                    ps.setInt(13, ass);
                    ps.setInt(14, midmark);
                    ps.setString(15, sid);
                    ps.setString(16, subjectId);
                    ps.setString(17, sem);
                    ps.setString(18, year);
                    ps.setString(19, batchYear);
                    ps.setString(20, department);
                    ps.setString(21, mid);
                    ps.executeUpdate();
                    ps.close();
                } else {
                    ps = con.prepareStatement(
                        "INSERT INTO studentmidmarks (sid, sname, sub_id, student_sem, student_year, sbatch_year, smmdepartment, smmMid, marks_1a, marks_1b, marks_2a, marks_2b, marks_3a, marks_3b, marks_4a, marks_4b, marks_5a, marks_5b, marks_6a, marks_6b, ass, midmark) " +
                        "VALUES (?, (SELECT student_name FROM studentdetails WHERE student_id=?), ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
                    );
                    ps.setString(1, sid);
                    ps.setString(2, sid);
                    ps.setString(3, subjectId);
                    ps.setString(4, sem);
                    ps.setString(5, year);
                    ps.setString(6, batchYear);
                    ps.setString(7, department);
                    ps.setString(8, mid);
                    ps.setInt(9, m1a);
                    ps.setInt(10, m1b);
                    ps.setInt(11, m2a);
                    ps.setInt(12, m2b);
                    ps.setInt(13, m3a);
                    ps.setInt(14, m3b);
                    ps.setInt(15, m4a);
                    ps.setInt(16, m4b);
                    ps.setInt(17, m5a);
                    ps.setInt(18, m5b);
                    ps.setInt(19, m6a);
                    ps.setInt(20, m6b);
                    ps.setInt(21, ass);
                    ps.setInt(22, midmark);
                    ps.executeUpdate();
                    ps.close();
                }
            }
        }

        con.commit(); // Commit all changes
        out.println("<script type='text/javascript'>");
        out.println("alert('Marks saved successfully!');");
        out.println("window.location='enterMarks.jsp';");
        out.println("</script>");

    } catch (Exception e) {
        if (con != null) con.rollback();
        out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
    } finally {
        if (ps != null) try { ps.close(); } catch (Exception ignored) {}
        if (con != null) try { con.close(); } catch (Exception ignored) {}
    }
%>

