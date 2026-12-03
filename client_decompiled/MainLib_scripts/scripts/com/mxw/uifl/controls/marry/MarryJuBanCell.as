package com.mxw.uifl.controls.marry
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.controls.component.LeafBorder;
   import com.mxw.uifl.controls.spousal.WeddingWindowController;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class MarryJuBanCell extends Sprite
   {
      
      private var bg:LeafBorder;
      
      private var txt:TextArea2;
      
      private var _type:int;
      
      private var btn:MButton3;
      
      public function MarryJuBanCell(param1:int, param2:uint = 16777215)
      {
         super();
         this._type = param1;
         this.bg = new LeafBorder(0);
         addChild(this.bg);
         this.txt = new TextArea2(param2);
         this.txt.adjustContent = false;
         this.txt.hasGlow = true;
         this.txt.paddingH = 0;
         this.txt.leading = 4;
         addChild(this.txt);
         this.btn = new MButtonF();
         this.btn.width = UIConfig.btn_width_four;
         this.btn.text = LangUtil.get("MARRY_JUBAN_BTN_TXT");
         addChild(this.btn);
         this.btn.addEventListener(MouseEvent.CLICK,this.juBanHandler,false,0,true);
      }
      
      public function setSize(param1:int, param2:int) : void
      {
         this.bg.setSize(param1,param2);
         this.txt.setSize(param1 - 2 * UIConfig.CONTENT_GAP,param2 - UIConfig.CONTENT_GAP);
         this.txt.setPosition(UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         this.btn.x = param1 - this.btn.width - UIConfig.BORDER_GAP;
         this.btn.y = param2 - this.btn.height - UIConfig.BORDER_GAP;
      }
      
      private function juBanHandler(param1:MouseEvent) : void
      {
         if(!WeddingWindowController.getInstance().isWedding)
         {
            API.ui.addNotice(LangUtil.get("MARRY_CLICK_JUBAN_BTN_TIP"));
            return;
         }
         var _loc2_:int = -1;
         switch(this._type)
         {
            case MarryTableManager.MARRY_PUTONG:
               _loc2_ = MarryTableManager.MARRY_PUTONG;
               break;
            case MarryTableManager.MARRY_FUGUI:
               _loc2_ = MarryTableManager.MARRY_FUGUI;
               break;
            case MarryTableManager.MARRY_HAOMEN:
               _loc2_ = MarryTableManager.MARRY_HAOMEN;
         }
         MarryTableManager.getInstance().requestMarryJuBan(API.dataCenter.stats.id,_loc2_);
      }
      
      public function set btnVisible(param1:Boolean) : void
      {
         if(this.btn)
         {
            this.btn.visible = param1;
         }
      }
      
      public function set contentTxt(param1:String) : void
      {
         this.txt.htmlText = param1;
      }
      
      public function set title(param1:String) : void
      {
         this.bg.labelText = param1;
      }
   }
}

