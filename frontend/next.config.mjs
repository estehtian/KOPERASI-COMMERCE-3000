const isVercel = process.env.VERCEL === "1";

// Vercel manages Next.js serverless output itself. Keep standalone output
// for Docker/self-hosted deployments only.
const nextConfig = isVercel ? {} : { output: "standalone" };

export default nextConfig;
