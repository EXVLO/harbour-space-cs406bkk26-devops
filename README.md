## Deployment health check

After deploying the binary, the Jenkins pipeline polls `http://target:4444/` and checks for the expected JSON response. It retries up to 10 times, waiting 2 seconds between attempts, and fails the build if the app does not respond correctly.

This catches cases where the binary copied successfully but the application failed to start or serve the expected response. Without this check, Jenkins could report a successful deployment even though the app is unavailable.

P.S I did not read this part so I had everything already pushed to main so I created branch just to add this