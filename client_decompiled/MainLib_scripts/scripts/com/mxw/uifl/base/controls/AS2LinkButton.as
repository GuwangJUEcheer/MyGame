package com.mxw.uifl.base.controls
{
   public class AS2LinkButton extends ProgramButton
   {
      
      public var clickFun:Function;
      
      public var linkComponent:AS2LinkCompoment;
      
      public function AS2LinkButton(param1:String = "")
      {
         super();
         this.linkComponent = new AS2LinkCompoment("UISwf_LinkAs2",param1,this.removeEvent,this.clickHandler,this.overHandler,this.outHandler);
         this.addChildAt(this.linkComponent,numChildren);
         this.mouseChildren = true;
      }
      
      override protected function setRealSize() : void
      {
         super.setRealSize();
         if(this.linkComponent)
         {
            this.linkComponent.setSize(_width,_height);
         }
      }
      
      public function clickHandler() : void
      {
         if(this.clickFun != null)
         {
            this.clickFun();
         }
      }
      
      public function overHandler() : void
      {
         _state = STATE_OVER;
         updateState();
      }
      
      public function outHandler() : void
      {
         _state = STATE_UP;
         updateState();
      }
      
      public function removeEvent() : void
      {
         removeMouseEventLisener();
      }
   }
}

