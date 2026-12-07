package com.mxw.uifl.controls.guwan
{
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.common.ui.textParser.StructuredText;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   
   public class GuwanshoujiInfoPanelCell extends Sprite
   {
      
      private var mobNameMc:Sprite;
      
      private var itemCount:MLabel;
      
      private var itemName:MLabel;
      
      public function GuwanshoujiInfoPanelCell()
      {
         super();
         this.init();
      }
      
      private function init() : void
      {
         this.itemName = BaseUtil.getLabel("",UIConfig.UI_GREEN,true);
         this.setTextFieldXYWH(this.itemName,0,0,112);
         this.itemCount = BaseUtil.getLabel("",UIConfig.UI_GREEN,true);
         this.setTextFieldXYWH(this.itemCount,this.itemName.x + this.itemName.width + 10,0,88);
         this.itemName.mouseEnabled = this.itemCount.mouseEnabled = false;
      }
      
      public function setTextFieldData(param1:Object, param2:int) : void
      {
         this.destroy();
         this.itemName.htmlText = StringTool.getItemString(param1.id);
         if(param2 == param1.count)
         {
            this.itemCount.htmlText = "<font color=\"#00ff00\">" + param2 + "</font>" + "<font color=\"#00ff00\">" + "/" + param1.count + "</font>";
         }
         else
         {
            this.itemCount.htmlText = "<font color=\"#ff0000\">" + param2 + "</font>" + "<font color=\"#ffffff\">" + "/" + param1.count + "</font>";
         }
         if(this.mobNameMc)
         {
            this.removeChild(this.mobNameMc);
            this.mobNameMc = null;
         }
         this.mobNameMc = new StructuredText("#oc" + param1.mob + "-" + param1.map + "l#",123,true);
         this.mobNameMc.x = this.itemCount.x + this.itemCount.width + 10;
         StructuredText(this.mobNameMc).getString();
         this.mobNameMc.width = UIConfig.btn_width_seven;
         this.mobNameMc.y = 0;
         addChild(this.mobNameMc);
      }
      
      public function destroy() : void
      {
         this.itemName.htmlText = "";
         this.itemCount.htmlText = "";
      }
      
      private function setTextFieldXYWH(param1:MLabel, param2:int, param3:int, param4:int, param5:int = 18) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3 - 2;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
   }
}

