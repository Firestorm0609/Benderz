// Static site worker for the Benderz fight page. All files come from fight/.
export default {
  fetch(request, env) {
    if (!env.ASSETS) return new Response("Not found", { status: 404 });
    return env.ASSETS.fetch(request);
  },
};
