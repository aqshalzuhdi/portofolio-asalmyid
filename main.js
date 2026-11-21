/**
 * ============================================================================
 * GOOGLE APPS SCRIPT WEB APP ENTRY POINTS
 * ============================================================================
 */
function doGet(e) {
  return dispatchHttpRequest(e, "GET");
}

function doPost(e) {
  return dispatchHttpRequest(e, "POST");
}