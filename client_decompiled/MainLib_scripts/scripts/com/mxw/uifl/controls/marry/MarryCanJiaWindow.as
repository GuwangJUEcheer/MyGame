package com.mxw.uifl.controls.marry
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class MarryCanJiaWindow extends UIWindow
   {
      
      private var songHongBaoBtn:MButton3;
      
      private var lable:MGlowLabel;
      
      private var coinIcon1:Sprite;
      
      private var value1:MTextInput2;
      
      private var value2:MLableInput;
      
      private var descTf:TextArea2;
      
      private var coinIcon:Sprite;
      
      private var lable1:MGlowLabel;
      
      private var lable2:MGlowLabel;
      
      private var value:MLableInput;
      
      private var marryTitle:MGlowLabel;
      
      private var shouMing:TextArea2;
      
      private var upSkin:Sprite;
      
      private var _id:int = MarryTableManager.getInstance().canJiaWinid;
      
      private var downSkin:Sprite;
      
      public function MarryCanJiaWindow()
      {
         super(300,330,true);
         title = LangUtil.get("MARRY_CANJIA_TITLE");
      }
      
      private function getTableName() : String
      {
         var _loc1_:int = MarryTableManager.getInstance().marryType;
         var _loc2_:String = MarryTableManager.marryName[_loc1_ - 1];
         var _loc3_:String = MarryTableManager.getInstance().mPlayerName;
         var _loc4_:String = MarryTableManager.getInstance().nPlayerName;
         return CN.replaceString(LangUtil.get("MARRY_CANJIA_NAMETF"),_loc3_,_loc4_,_loc2_);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
         if(MarryTableManager.getInstance().isSongHongBao)
         {
            MarryTableManager.getInstance().isSongHongBao = false;
         }
      }
      
      private function showSongHbView() : void
      {
         this.upSkin.height = 80;
         this.lable.visible = this.value.visible = this.shouMing.visible = false;
         this.value1.enableInput = true;
         this.value1.restrict = "0-9";
         this.value1.maxChars = 15;
         this.value1.text = String(MarryTableManager.getInstance().minMoney);
         this.value2.value = String(MarryTableManager.getInstance().hbCount);
         this.descTf.text = LangUtil.get("MARRY_CANJIA_SHOUMING");
         this.lable1.text = LangUtil.get("MARRY_CANJIA_LABLE1_TXT");
         this.lable2.text = LangUtil.get("MARRY_CANJIA_LABLE2_TXT");
         this.songHongBaoBtn.text = LangUtil.get("MARRY_SONGHONGBAO_BTN");
         this.songHongBaoBtn.width = UIConfig.btn_width_four;
         this.coinIcon.visible = this.coinIcon1.visible = true;
         this.drawLayer();
      }
      
      public function updateView() : void
      {
         if(MarryTableManager.getInstance().isSongHongBao)
         {
            this.showSongHbView();
         }
         else
         {
            this.showEatExpView();
         }
      }
      
      override protected function createChildren() : void
      {
         var _loc2_:Point = null;
         setContentBgPos(UIConfig.CONTENT_GAP,30);
         this.marryTitle = new MGlowLabel();
         this.marryTitle.adjustContent = false;
         this.marryTitle.showTip = false;
         this.marryTitle.setSize(_contentBg.width,22);
         this.marryTitle.htmlText = this.getTableName();
         this.marryTitle.color = this.getMarryNameColor();
         this.marryTitle.align = "center";
         addChild(this.marryTitle);
         this.upSkin = new ListSeparator_background();
         this.upSkin.width = _contentBg.width - 4;
         this.upSkin.height = 80;
         addChild(this.upSkin);
         var _loc1_:Point = new Point();
         _loc1_.x = UIConfig.BORDER_GAP;
         _loc1_.y = UIConfig.CONTENT_GAP;
         this.lable = this.createLable(LangUtil.get("MARRY_CANJIA_LABLE_TXT"),_loc1_,135);
         this.upSkin.addChild(this.lable);
         this.value = new MLableInput(false);
         this.value.value = "";
         this.value.valueAlign = "left";
         this.value.valueWidth = 100;
         this.upSkin.addChild(this.value);
         this.value.x = this.lable.x + this.lable.width;
         this.value.y = this.lable.y;
         this.descTf = new TextArea2(UIConfig.UI_RED);
         this.descTf.adjustContent = false;
         this.descTf.hasGlow = true;
         this.descTf.paddingH = 0;
         this.descTf.leading = 4;
         this.descTf.setSize(this.upSkin.width - 2 * UIConfig.CONTENT_GAP,60);
         addChild(this.descTf);
         this.downSkin = new ListSeparator_background();
         this.downSkin.width = _contentBg.width - 4;
         this.downSkin.height = 100;
         addChild(this.downSkin);
         _loc2_ = new Point();
         _loc2_.x = this.descTf.x;
         _loc2_.y = UIConfig.BORDER_GAP;
         var _loc3_:Number = _contentBg.width;
         this.lable1 = this.createLable("",_loc2_,_loc3_);
         this.downSkin.addChild(this.lable1);
         this.value1 = new MTextInput2();
         this.value1.align = "right";
         this.downSkin.addChild(this.value1);
         this.value1.x = (_contentBg.width - this.value1.width >> 1) - 5;
         this.value1.y = this.lable1.y + this.lable1.height;
         this.value1.width = this.value.width;
         this.coinIcon = new MIconGoldCoinF();
         this.downSkin.addChild(this.coinIcon);
         this.coinIcon.x = this.value1.x + 2;
         this.coinIcon.y = this.value1.y + 2;
         _loc2_.y = this.value1.y + this.value1.height + UIConfig.BORDER_GAP;
         this.lable2 = this.createLable("",_loc2_,_loc3_);
         this.downSkin.addChild(this.lable2);
         this.value2 = new MLableInput(false);
         this.value2.valueAlign = "right";
         this.downSkin.addChild(this.value2);
         this.value2.x = _contentBg.width - this.value2.width >> 1;
         this.value2.y = this.lable2.y + this.lable1.height;
         this.coinIcon1 = new MIconGoldCoinF();
         this.downSkin.addChild(this.coinIcon1);
         this.coinIcon1.x = this.value2.x + 2;
         this.coinIcon1.y = this.value2.y + 2;
         this.songHongBaoBtn = new MButtonF();
         this.songHongBaoBtn.width = UIConfig.btn_width_four;
         this.songHongBaoBtn.addEventListener(MouseEvent.CLICK,this.songHbHandler,false,0,true);
         addChild(this.songHongBaoBtn);
         this.shouMing = new TextArea2(UIConfig.UI_GREEN);
         this.shouMing.adjustContent = false;
         this.shouMing.hasGlow = true;
         this.shouMing.paddingH = 0;
         this.shouMing.leading = 4;
         this.shouMing.setSize(this.upSkin.width - 2 * UIConfig.CONTENT_GAP,40);
         addChild(this.shouMing);
         this.shouMing.text = LangUtil.get("MARRY_CANJIA_SHUOMING_TXT");
         this.updateView();
      }
      
      override protected function drawWindowLayout() : void
      {
         super.drawWindowLayout();
         _contentBg.height = _height - 60;
      }
      
      private function showEatExpView() : void
      {
         this.upSkin.height = 35;
         this.lable.visible = this.value.visible = this.shouMing.visible = true;
         this.value1.enableInput = false;
         this.descTf.text = LangUtil.get("MARRY_CANJIA_SHIYONG_DESC_TXT");
         this.lable1.text = LangUtil.get("MARRY_CANJIA_SHIYONG_LABLE1_TXT");
         this.lable2.text = LangUtil.get("MARRY_CANJIA_SHIYONG_LABLE2_TXT");
         this.songHongBaoBtn.text = LangUtil.get("MARRY_CANJIA_SHIYONG_BTN_TXT");
         this.songHongBaoBtn.width = UIConfig.btn_width_four * 2;
         this.coinIcon.visible = this.coinIcon1.visible = false;
         var _loc1_:String = String(MarryTableManager.getInstance().curRenshu);
         var _loc2_:String = String(MarryTableManager.getInstance().useExp);
         var _loc3_:String = String(MarryTableManager.getInstance().useZq);
         this.value.value = _loc1_;
         this.value1.text = _loc2_;
         this.value2.value = _loc3_;
         this.drawLayer();
      }
      
      private function getMarryNameColor() : uint
      {
         var _loc1_:uint = UIConfig.UI_ORANGE;
         switch(MarryTableManager.getInstance().marryType)
         {
            case MarryTableManager.MARRY_PUTONG:
               _loc1_ = UIConfig.UI_WHITE;
               break;
            case MarryTableManager.MARRY_FUGUI:
               _loc1_ = UIConfig.UI_BLUE;
               break;
            case MarryTableManager.MARRY_HAOMEN:
               _loc1_ = UIConfig.UI_PINK;
         }
         return _loc1_;
      }
      
      private function drawLayer() : void
      {
         this.marryTitle.setPosition(_contentBg.x + UIConfig.CONTENT_GAP,_contentBg.y + UIConfig.TEXT_GAP);
         this.upSkin.x = _contentBg.x + 2;
         this.upSkin.y = this.marryTitle.y + this.marryTitle.height;
         this.descTf.setPosition(this.upSkin.x + UIConfig.CONTENT_GAP,this.upSkin.y + this.upSkin.height);
         this.downSkin.x = _contentBg.x + 2;
         this.downSkin.y = this.descTf.y + this.descTf.height;
         this.songHongBaoBtn.x = (_width - this.songHongBaoBtn.width) / 2;
         this.songHongBaoBtn.y = _height - this.songHongBaoBtn.height - UIConfig.BORDER_GAP;
         this.shouMing.setPosition(this.downSkin.x + UIConfig.CONTENT_GAP,this.downSkin.y + this.downSkin.height);
      }
      
      private function createLable(param1:String, param2:Point, param3:Number) : MGlowLabel
      {
         var _loc4_:MGlowLabel = new MGlowLabel();
         _loc4_.adjustContent = false;
         _loc4_.color = UIConfig.UI_WHITE;
         _loc4_.align = "left";
         _loc4_.setPosition(param2.x,param2.y - 2);
         _loc4_.setSize(param3,22);
         _loc4_.text = param1;
         return _loc4_;
      }
      
      private function songHbHandler(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         if(MarryTableManager.getInstance().isSongHongBao)
         {
            _loc2_ = int(this.value1.text);
            if(API.dataCenter.cocoNuts < _loc2_)
            {
               API.ui.addNotice(LangUtil.get("UNION_QUITE_SORRY_NOT_COIN_YOU"));
               return;
            }
            _loc3_ = MarryTableManager.getInstance().mPlayerId;
            _loc4_ = MarryTableManager.getInstance().marryCannel;
            MarryTableManager.getInstance().requestSongHongBao(_loc3_,_loc2_,_loc4_);
         }
         else
         {
            _loc5_ = MarryTableManager.getInstance().curPid;
            _loc6_ = MarryTableManager.getInstance().curTableid;
            _loc7_ = MarryTableManager.getInstance().curChannel;
            MarryTableManager.getInstance().requestEatMarryTable(_loc5_,_loc6_,_loc7_);
         }
         this.onCloseBtnClick(null);
      }
   }
}

