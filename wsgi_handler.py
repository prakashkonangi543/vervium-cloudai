"""
WSGI Handler for AWS Lambda
Bridges Flask app with AWS Lambda + API Gateway
"""

try:
    import unzip_requirements
except ImportError:
    pass

from app import app

# AWS Lambda handler
def handler(event, context):
    """
    AWS Lambda handler function
    
    Args:
        event: AWS Lambda event object
        context: AWS Lambda context object
    
    Returns:
        Response from Flask application
    """
    return app(event, context)
