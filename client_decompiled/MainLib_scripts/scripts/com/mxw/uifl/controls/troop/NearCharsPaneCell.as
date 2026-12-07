package com.mxw.uifl.controls.troop
{
   import com.mxw.common.tools.JobTool;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.controls.component.CommonItemRenderer;
   
   public class NearCharsPaneCell extends CommonItemRenderer
   {
      
      public var familyText:MLabel;
      
      public var titleText:MLabel;
      
      public var jobText:MLabel;
      
      public var levelText:MLabel;
      
      public var nameText:MLabel;
      
      public function NearCharsPaneCell()
      {
         super(479,21);
         this.nameText = cretateLabel(115,0);
         this.levelText = cretateLabel(40,115);
         this.jobText = cretateLabel(100,155);
         this.familyText = cretateLabel(110,255);
         this.titleText = cretateLabel(110,365);
      }
      
      override public function set data(param1:Object) : void
      {
         _data = param1;
         this.nameText.text = param1.charName;
         this.levelText.text = param1.charLevel;
         this.jobText.text = JobTool.getJobString(param1.jobId);
         this.familyText.text = param1.hasOwnProperty("banghuiName") && param1.banghuiName != "" ? param1.banghuiName : "-";
         this.titleText.text = param1.hasOwnProperty("charTitle") && param1.charTitle != "" ? param1.charTitle : "-";
      }
   }
}

