/**
 * Neuraltale API Gateway - Cloudflare Worker
 * Routes requests to appropriate microservice workers
 */

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    const path = url.pathname;

    // CORS headers for all responses
    const corsHeaders = {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    };

    // Handle preflight requests
    if (request.method === 'OPTIONS') {
      return new Response(null, { headers: corsHeaders });
    }

    try {
      let response;

      // Route to appropriate service based on path
      if (path.startsWith('/products')) {
        response = await env.PRODUCT_SERVICE.fetch(request);
      } else if (path.startsWith('/orders')) {
        response = await env.ORDER_SERVICE.fetch(request);
      } else if (path.startsWith('/payments')) {
        response = await env.PAYMENT_SERVICE.fetch(request);
      } else if (path.startsWith('/auth') || path.startsWith('/users')) {
        response = await env.AUTH_SERVICE.fetch(request);
      } else if (path.startsWith('/health')) {
        return new Response(JSON.stringify({
          status: 'ok',
          timestamp: Date.now(),
          service: 'api-gateway'
        }), {
          headers: { 
            'Content-Type': 'application/json',
            ...corsHeaders 
          }
        });
      } else {
        return new Response(JSON.stringify({ 
          message: 'Service not found' 
        }), {
          status: 404,
          headers: { 
            'Content-Type': 'application/json',
            ...corsHeaders 
          }
        });
      }

      // Add CORS headers to service response
      const newResponse = new Response(response.body, {
        status: response.status,
        statusText: response.statusText,
        headers: {
          ...Object.fromEntries(response.headers),
          ...corsHeaders
        }
      });

      return newResponse;

    } catch (error) {
      console.error('API Gateway Error:', error);
      return new Response(JSON.stringify({ 
        message: 'Internal Server Error',
        error: error.message 
      }), {
        status: 500,
        headers: { 
          'Content-Type': 'application/json',
          ...corsHeaders 
        }
      });
    }
  },
};