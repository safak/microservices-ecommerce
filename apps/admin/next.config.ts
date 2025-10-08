import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Remove static export for now due to Clerk dynamic routes
  // output: "export",
  // trailingSlash: true,
  // skipTrailingSlashRedirect: true,
  images:{
    // unoptimized: true, // Only needed for static export
    remotePatterns:[
      {
        protocol:"https",
        hostname:"images.pexels.com",
      },
      {
        protocol:"https",
        hostname:"img.clerk.com",
      },
      {
        protocol:"https",
        hostname:"res.cloudinary.com",
      }
    ]
  }
};

export default nextConfig;
