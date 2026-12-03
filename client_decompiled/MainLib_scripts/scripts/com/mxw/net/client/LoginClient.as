package com.mxw.net.client
{
   import com.mxw.net.client.handlers.login.LoginProcessor;
   
   public class LoginClient extends BaseClient
   {
      
      private var loginProcessor_:LoginProcessor = new LoginProcessor();
      
      public function LoginClient(param1:String, param2:int)
      {
         super(param1,param2);
      }
      
      override protected function getProcessors() : Array
      {
         var _loc1_:Array = super.getProcessors();
         _loc1_.push(this.loginProcessor_);
         return _loc1_;
      }
      
      public function get loginProcessor() : LoginProcessor
      {
         return this.loginProcessor_;
      }
      
      public function set loginListener(param1:ILoginClientListener) : void
      {
         baseListener = param1;
      }
      
      public function get loginListener() : ILoginClientListener
      {
         return baseListener as ILoginClientListener;
      }
   }
}

