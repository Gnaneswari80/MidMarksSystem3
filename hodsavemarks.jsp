<%@ page import="java.sql.*, java.util.*" %>  
<%
String batchYear = request.getParameter("batchYear");
String sem = request.getParameter("sem");
String year = request.getParameter("year");
String department = request.getParameter("department");
String subjectId = request.getParameter("subjectId");

Class.forName("com.mysql.cj.jdbc.Driver");
Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/midmarks_db","root","");
conn.setAutoCommit(false);

try {
    // Prepare check and insert for questionmaxmarks
    String checkMaxSql = "SELECT COUNT(*) FROM questionmaxmarks WHERE qmmBatchyear=? AND qmmSubjectId=? AND qmmSem=? AND qmmYear=? AND qmmMid=?";
    PreparedStatement psCheckMax = conn.prepareStatement(checkMaxSql);

    String insertMaxSql = "INSERT INTO questionmaxmarks (qmmBatchyear, qmmSubjectId, qmmSem, qmmYear, qmmMid, max_1a, max_1b, max_2a, max_2b, max_3a, max_3b, max_4a, max_4b, max_5a, max_5b, max_6a, max_6b, qmmass) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
    PreparedStatement psInsertMax = conn.prepareStatement(insertMaxSql);

    for (String mid : new String[] {"mid1", "mid2"}) {
        psCheckMax.setString(1, batchYear);
        psCheckMax.setString(2, subjectId);
        psCheckMax.setString(3, sem);
        psCheckMax.setString(4, year);
        psCheckMax.setString(5, mid);

        ResultSet rsMax = psCheckMax.executeQuery();
        rsMax.next();
        int countMax = rsMax.getInt(1);
        rsMax.close();

        if (countMax > 0) {
            // Update existing max marks
            String updateMaxSql = "UPDATE questionmaxmarks SET max_1a=?, max_1b=?, max_2a=?, max_2b=?, max_3a=?, max_3b=?, max_4a=?, max_4b=?, max_5a=?, max_5b=?, max_6a=?, max_6b=?, qmmass=? WHERE qmmBatchyear=? AND qmmSubjectId=? AND qmmSem=? AND qmmYear=? AND qmmMid=?";
            PreparedStatement psMaxUpdate = conn.prepareStatement(updateMaxSql);

            int prefix = mid.equals("mid1") ? 1 : 2;
            for (int i = 0; i <= 11; i++) {  // 12 max mark columns
                psMaxUpdate.setInt(i + 1, Integer.parseInt(request.getParameter("max" + prefix + "_" + i)));
            }
            psMaxUpdate.setInt(13, Integer.parseInt(request.getParameter("max" + prefix + "_12"))); // qmmass

            psMaxUpdate.setString(14, batchYear);
            psMaxUpdate.setString(15, subjectId);
            psMaxUpdate.setString(16, sem);
            psMaxUpdate.setString(17, year);
            psMaxUpdate.setString(18, mid);

            psMaxUpdate.executeUpdate();
            psMaxUpdate.close();
        } else {
            // Insert new max marks record
            psInsertMax.setString(1, batchYear);
            psInsertMax.setString(2, subjectId);
            psInsertMax.setString(3, sem);
            psInsertMax.setString(4, year);
            psInsertMax.setString(5, mid);
            int prefix = mid.equals("mid1") ? 1 : 2;
            for (int i = 0; i <= 11; i++) {
                psInsertMax.setInt(6 + i, Integer.parseInt(request.getParameter("max" + prefix + "_" + i)));
            }
            psInsertMax.setInt(18, Integer.parseInt(request.getParameter("max" + prefix + "_12"))); // qmmass

            psInsertMax.executeUpdate();
        }
    }

    // Prepare statements for studentmidmarks
    String checkSql = "SELECT COUNT(*) FROM studentmidmarks WHERE sub_id=? AND student_sem=? AND student_year=? AND sbatch_year=? AND smmdepartment=? AND smmMid=? AND sid=?";
    PreparedStatement psCheck = conn.prepareStatement(checkSql);

    String updateSql = "UPDATE studentmidmarks SET sname=?, marks_1a=?, marks_1b=?, marks_2a=?, marks_2b=?, marks_3a=?, marks_3b=?, marks_4a=?, marks_4b=?, marks_5a=?, marks_5b=?, marks_6a=?, marks_6b=?, ass=?, midmark=? WHERE sub_id=? AND student_sem=? AND student_year=? AND sbatch_year=? AND smmdepartment=? AND smmMid=? AND sid=?";
    PreparedStatement psUpdate = conn.prepareStatement(updateSql);

    String insertSql = "INSERT INTO studentmidmarks (sid, sname, sub_id, student_sem, student_year, sbatch_year, smmdepartment, smmMid, marks_1a, marks_1b, marks_2a, marks_2b, marks_3a, marks_3b, marks_4a, marks_4b, marks_5a, marks_5b, marks_6a, marks_6b, ass, midmark) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
    PreparedStatement psInsert = conn.prepareStatement(insertSql);

    // For fetching student names from DB
    PreparedStatement psGetName = conn.prepareStatement("SELECT student_name FROM studentdetails WHERE student_id=?");

    // Maps for mid marks
    Map<String, int[]> mid1MarksMap = new HashMap<>();
    Map<String, int[]> mid2MarksMap = new HashMap<>();

    Enumeration<String> paramNames = request.getParameterNames();
    while (paramNames.hasMoreElements()) {
        String paramName = paramNames.nextElement();

        if (paramName.startsWith("mid1_")) {
            String[] parts = paramName.split("_");
            if (parts.length == 3) {
                String sid = parts[1];
                int idx = Integer.parseInt(parts[2]);
                int mark = 0;
                try { mark = Integer.parseInt(request.getParameter(paramName)); } catch(Exception e) {}
                int[] marks = mid1MarksMap.getOrDefault(sid, new int[13]);
                marks[idx] = mark;
                mid1MarksMap.put(sid, marks);
            }
        } else if (paramName.startsWith("mid2_")) {
            String[] parts = paramName.split("_");
            if (parts.length == 3) {
                String sid = parts[1];
                int idx = Integer.parseInt(parts[2]);
                int mark = 0;
                try { mark = Integer.parseInt(request.getParameter(paramName)); } catch(Exception e) {}
                int[] marks = mid2MarksMap.getOrDefault(sid, new int[13]);
                marks[idx] = mark;
                mid2MarksMap.put(sid, marks);
            }
        }
    }

    // Save mid1 marks
    for (String sid : mid1MarksMap.keySet()) {
        int[] marks = mid1MarksMap.get(sid);

        // Fetch student name from DB
        String sname = "";
        psGetName.setString(1, sid);
        ResultSet rsName = psGetName.executeQuery();
        if (rsName.next()) {
            sname = rsName.getString(1);
        }
        rsName.close();

        psCheck.setString(1, subjectId);
        psCheck.setString(2, sem);
        psCheck.setString(3, year);
        psCheck.setString(4, batchYear);
        psCheck.setString(5, department);
        psCheck.setString(6, "mid1");
        psCheck.setString(7, sid);
        ResultSet rs = psCheck.executeQuery();
        rs.next();
        int count = rs.getInt(1);
        rs.close();

        int ass = marks[12];
        int midmark = 0;

        if (count > 0) { // UPDATE
            psUpdate.setString(1, sname);
            for (int i=0; i<12; i++) psUpdate.setInt(i+2, marks[i]);
            psUpdate.setInt(14, ass);
            psUpdate.setInt(15, midmark);
            psUpdate.setString(16, subjectId);
            psUpdate.setString(17, sem);
            psUpdate.setString(18, year);
            psUpdate.setString(19, batchYear);
            psUpdate.setString(20, department);
            psUpdate.setString(21, "mid1");
            psUpdate.setString(22, sid);
            psUpdate.executeUpdate();
        } else { // INSERT
            psInsert.setString(1, sid);
            psInsert.setString(2, sname);
            psInsert.setString(3, subjectId);
            psInsert.setString(4, sem);
            psInsert.setString(5, year);
            psInsert.setString(6, batchYear);
            psInsert.setString(7, department);
            psInsert.setString(8, "mid1");
            for (int i=0; i<12; i++) psInsert.setInt(9+i, marks[i]);
            psInsert.setInt(21, ass);
            psInsert.setInt(22, midmark);
            psInsert.executeUpdate();
        }
    }

    // Save mid2 marks
    for (String sid : mid2MarksMap.keySet()) {
        int[] marks = mid2MarksMap.get(sid);

        // Fetch student name from DB
        String sname = "";
        psGetName.setString(1, sid);
        ResultSet rsName = psGetName.executeQuery();
        if (rsName.next()) {
            sname = rsName.getString(1);
        }
        rsName.close();

        psCheck.setString(1, subjectId);
        psCheck.setString(2, sem);
        psCheck.setString(3, year);
        psCheck.setString(4, batchYear);
        psCheck.setString(5, department);
        psCheck.setString(6, "mid2");
        psCheck.setString(7, sid);
        ResultSet rs = psCheck.executeQuery();
        rs.next();
        int count = rs.getInt(1);
        rs.close();

        int ass = marks[12];
        int midmark = 0;

        if (count > 0) { // UPDATE
            psUpdate.setString(1, sname);
            for (int i=0; i<12; i++) psUpdate.setInt(i+2, marks[i]);
            psUpdate.setInt(14, ass);
            psUpdate.setInt(15, midmark);
            psUpdate.setString(16, subjectId);
            psUpdate.setString(17, sem);
            psUpdate.setString(18, year);
            psUpdate.setString(19, batchYear);
            psUpdate.setString(20, department);
            psUpdate.setString(21, "mid2");
            psUpdate.setString(22, sid);
            psUpdate.executeUpdate();
        } else { // INSERT
            psInsert.setString(1, sid);
            psInsert.setString(2, sname);
            psInsert.setString(3, subjectId);
            psInsert.setString(4, sem);
            psInsert.setString(5, year);
            psInsert.setString(6, batchYear);
            psInsert.setString(7, department);
            psInsert.setString(8, "mid2");
            for (int i=0; i<12; i++) psInsert.setInt(9+i, marks[i]);
            psInsert.setInt(21, ass);
            psInsert.setInt(22, midmark);
            psInsert.executeUpdate();
        }
    }

    conn.commit();
%>
<script>
    alert("Marks saved successfully!");
    window.location.href = "hodviewmarks.jsp";
</script>
<%
} catch(Exception ex) {
    conn.rollback();
%>
<script>
    alert("Error saving marks: <%= ex.getMessage().replace("\"", "\\\"") %>");
</script>
<%
} finally {
    if(conn != null) try { conn.close(); } catch(Exception e) {}
}
%>

