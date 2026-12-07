package com.mxw.net.client.handlers
{
   public final class RegisterInfo
   {
      
      public var handler:Function;
      
      public var code:int;
      
      public function RegisterInfo(param1:int, param2:Function)
      {
         super();
         this.code = param1;
         this.handler = param2;
      }
   }
}

