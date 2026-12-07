package com.mxw.uifl.controls.muyedazhan
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.roles.avatar.CharacterSprite;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.controls.component.LeafBorder;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class ZhanDouResultWindow extends UIWindow
   {
      
      private static const CHAR_WIDTH:Number = 146;
      
      private static const CHAR_HEIGHT:Number = 218;
      
      private var _lanJiFen:MGlowLabel;
      
      private var _muyeManager:MuYeDaZhanManager = MuYeDaZhanManager.getInstance();
      
      private var _closeBtn:MButton3;
      
      private var _lanTeamInfo:MGlowLabel;
      
      private var _hongJiFen:MGlowLabel;
      
      private var _loader:UISwfMovieClipAgent;
      
      private var _geRenTeamJiFen:MGlowLabel;
      
      private var _hongTeamInfo:MGlowLabel;
      
      private var _lanJiSha:MGlowLabel;
      
      private var _rightBg:LeafBorder;
      
      private var _charBackground:Sprite;
      
      private var _shangDianBtn:MButton3;
      
      private var _zyBg:Sprite;
      
      private var _hongJiSha:MGlowLabel;
      
      private var _titleCnt:MGlowLabel;
      
      private var _zongJiFen:MGlowLabel;
      
      private var _titleJF:MGlowLabel;
      
      private var _charBg:Sprite;
      
      private var _geRenKillCnt:MGlowLabel;
      
      private var _myImgChar:CharacterSprite;
      
      private var _geRenLianZhan:MGlowLabel;
      
      private var _geRenJiFenCnt:MGlowLabel;
      
      private var _titleZy:MGlowLabel;
      
      private var _helpInfo:TextArea2;
      
      public function ZhanDouResultWindow()
      {
         super(364,343,true);
         title = LangUtil.get("MUYEBATTLE_RESULT_TITLE");
      }
      
      private function updateView() : void
      {
         var _loc1_:int = 0;
         this._hongJiFen.htmlText = this._muyeManager.getTeam1JiFenCnt(MuYeDaZhanManager.TEAM_1).toString();
         this._hongJiSha.htmlText = this._muyeManager.team1KillCnt.toString();
         this._lanJiFen.htmlText = this._muyeManager.getTeam1JiFenCnt(MuYeDaZhanManager.TEAM_2).toString();
         this._lanJiSha.htmlText = this._muyeManager.team2KillCnt.toString();
         _loc1_ = this._muyeManager.overKillCnt;
         this._geRenKillCnt.htmlText = CN.replaceString(LangUtil.get("MUYEBATTLE_RESULT_GEREN_INFO_1"),_loc1_);
         _loc1_ = this._muyeManager.overFrame;
         this._geRenJiFenCnt.htmlText = CN.replaceString(LangUtil.get("MUYEBATTLE_RESULT_GEREN_INFO_2"),_loc1_);
         _loc1_ = this._muyeManager.combo;
         this._geRenLianZhan.htmlText = CN.replaceString(LangUtil.get("MUYEBATTLE_RESULT_GEREN_INFO_3"),_loc1_);
         _loc1_ = this._muyeManager.getTeamRankById(API.dataCenter.stats.id);
         this._geRenTeamJiFen.htmlText = CN.replaceString(LangUtil.get("MUYEBATTLE_RESULT_GEREN_INFO_4"),_loc1_);
         _loc1_ = this._muyeManager.totalJiFen;
         this._zongJiFen.htmlText = CN.replaceString(LangUtil.get("MUYEBATTLE_RESULT_GEREN_INFO_5"),_loc1_);
      }
      
      override protected function createChildren() : void
      {
         this._loader = new UISwfMovieClipAgent("UISwf_RankWindow_CharBg",true);
         if(this._loader.content)
         {
            this.onComplete(null);
         }
         else
         {
            ProgressView.showProgress(this);
            this._loader.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onComplete);
         }
      }
      
      override protected function drawWindowLayout() : void
      {
         super.drawWindowLayout();
         _contentBg.height = _height - 45;
      }
      
      private function onComplete(param1:Event) : void
      {
         var _loc4_:int = 0;
         var _loc5_:Sprite = null;
         if(param1)
         {
            ProgressView.hideProgress(this);
            this._loader.mcIgnoreLoading.removeEventListener(Event.COMPLETE,this.onComplete);
         }
         this._charBackground = new UISwfMovieClipAgent("UISwf_MuYeBattle_rsbg",true).mcIgnoreLoading;
         this._charBackground.x = UIConfig.BORDER_GAP;
         this._charBackground.y = UIConfig.BORDER_GAP;
         Sprite(_contentBg).addChild(this._charBackground);
         this._charBg = this._loader.mcIgnoreLoading;
         this._charBg.x = UIConfig.BORDER_GAP;
         this._charBg.y = UIConfig.BORDER_GAP;
         this._charBg.width = 166;
         Sprite(_contentBg).addChild(this._charBg);
         this.setImgChar(API.dataCenter.stats.face);
         this._zyBg = new MPane_background();
         this._zyBg.width = 166;
         this._zyBg.height = 80;
         this._zyBg.x = UIConfig.BORDER_GAP;
         this._zyBg.y = UIConfig.BORDER_GAP + 210;
         Sprite(_contentBg).addChild(this._zyBg);
         this._rightBg = new LeafBorder(30);
         this._rightBg.setSize(170,_contentBg.height - UIConfig.CONTENT_GAP - 19);
         this._rightBg.setPosition(UIConfig.BORDER_GAP + 168,UIConfig.BORDER_GAP + 18);
         this._rightBg.labelText = LangUtil.get("MUYEBATTLE_RESULT_RIGHT_TITLE");
         Sprite(_contentBg).addChild(this._rightBg);
         var _loc2_:Array = LangUtil.get("MUYEBATTLE_RESULT_SMALL_TITLE").split("#");
         var _loc3_:Point = new Point();
         _loc3_.x = UIConfig.BORDER_GAP;
         _loc3_.y = 2;
         _loc4_ = 50;
         this._titleZy = this.createListLable(_loc2_[0],_loc3_,_loc4_);
         this._zyBg.addChild(this._titleZy);
         _loc3_.x += _loc4_;
         _loc4_ = 50;
         this._titleJF = this.createListLable(_loc2_[1],_loc3_,_loc4_);
         this._zyBg.addChild(this._titleJF);
         _loc3_.x += _loc4_;
         _loc4_ = 60;
         this._titleCnt = this.createListLable(_loc2_[2],_loc3_,_loc4_,false);
         this._zyBg.addChild(this._titleCnt);
         this._titleZy.color = this._titleJF.color = this._titleCnt.color = UIConfig.UI_ZHONG_SE;
         _loc5_ = new UISwfMovieClipAgent("UISwf_RankWindow_Line",true).mcIgnoreLoading;
         _loc5_.width = this._zyBg.width;
         _loc5_.y = 22;
         this._zyBg.addChild(_loc5_);
         _loc3_.x = UIConfig.CONTENT_GAP;
         _loc3_.y = 27;
         _loc4_ = 50;
         this._hongTeamInfo = this.createListLable(LangUtil.get("MUYEBATTLE_TEAM1_NAME"),_loc3_,_loc4_,false);
         this._zyBg.addChild(this._hongTeamInfo);
         this._hongTeamInfo.align = "left";
         _loc3_.x += _loc4_;
         this._hongJiFen = this.createListLable("",_loc3_,_loc4_,false);
         this._zyBg.addChild(this._hongJiFen);
         this._hongJiFen.align = "center";
         _loc3_.x += _loc4_;
         this._hongJiSha = this.createListLable("",_loc3_,_loc4_,false);
         this._zyBg.addChild(this._hongJiSha);
         this._hongJiSha.align = "center";
         var _loc6_:Sprite = new UISwfMovieClipAgent("UISwf_RankWindow_Line",true).mcIgnoreLoading;
         _loc6_.width = this._zyBg.width;
         _loc6_.y = 50;
         this._zyBg.addChild(_loc6_);
         _loc3_.x = UIConfig.CONTENT_GAP;
         _loc3_.y = 53;
         this._lanTeamInfo = this.createListLable(LangUtil.get("MUYEBATTLE_TEAM2_NAME"),_loc3_,_loc4_,false);
         this._zyBg.addChild(this._lanTeamInfo);
         this._lanTeamInfo.align = "left";
         _loc3_.x += _loc4_;
         this._lanJiFen = this.createListLable("",_loc3_,_loc4_,false);
         this._zyBg.addChild(this._lanJiFen);
         this._lanJiFen.align = "center";
         _loc3_.x += _loc4_;
         this._lanJiSha = this.createListLable("",_loc3_,_loc4_,false);
         this._zyBg.addChild(this._lanJiSha);
         this._lanJiSha.align = "center";
         var _loc7_:int = 0;
         var _loc8_:int = 10;
         var _loc9_:int = this._rightBg.width - 30;
         this._geRenKillCnt = this.createLable(LangUtil.get("MUYEBATTLE_RESULT_GEREN_INFO_1"),_loc7_,_loc8_,_loc9_,false);
         _loc8_ += 25;
         this._geRenJiFenCnt = this.createLable(LangUtil.get("MUYEBATTLE_RESULT_GEREN_INFO_2"),_loc7_,_loc8_,_loc9_);
         _loc8_ += 30;
         this._geRenLianZhan = this.createLable(LangUtil.get("MUYEBATTLE_RESULT_GEREN_INFO_3"),_loc7_,_loc8_,_loc9_,false);
         _loc8_ += 25;
         this._geRenTeamJiFen = this.createLable(LangUtil.get("MUYEBATTLE_RESULT_GEREN_INFO_4"),_loc7_,_loc8_,_loc9_);
         _loc8_ += 30;
         this._zongJiFen = this.createLable(LangUtil.get("MUYEBATTLE_RESULT_GEREN_INFO_5"),_loc7_,_loc8_,_loc9_);
         _loc8_ += 30;
         _loc7_ = 2;
         this._helpInfo = new TextArea2();
         this._helpInfo.setSize(this._rightBg.width,88);
         this._helpInfo.paddingRight = 0;
         this._helpInfo.setPosition(_loc7_,_loc8_);
         this._helpInfo.htmlText = LangUtil.get("MUYEBATTLE_RESULT_GEREN_INFO_6");
         this._rightBg.addChild(this._helpInfo);
         this._shangDianBtn = new MButtonF();
         this._shangDianBtn.width = UIConfig.btn_width_four;
         this._shangDianBtn.text = LangUtil.get("MUYEBATTLE_SHANGDIAN_BTN");
         this._shangDianBtn.x = UIConfig.CONTENT_GAP;
         this._shangDianBtn.y = this._rightBg.height - 30;
         this._rightBg.addChild(this._shangDianBtn);
         this._shangDianBtn.addEventListener(MouseEvent.CLICK,this.duiHuanHandler);
         this._closeBtn = new MButtonF();
         this._closeBtn.width = UIConfig.btn_width_four;
         this._closeBtn.text = LangUtil.get("MUYEBATTLE_RESULT_CLOSE_BTN");
         this._closeBtn.x = this._rightBg.width - this._closeBtn.width - 5;
         this._closeBtn.y = this._rightBg.height - 30;
         this._rightBg.addChild(this._closeBtn);
         this._closeBtn.addEventListener(MouseEvent.CLICK,this.closeHandler);
         this.updateView();
      }
      
      private function closeHandler(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
      }
      
      private function createLable(param1:String, param2:int, param3:int, param4:Number, param5:Boolean = true) : MGlowLabel
      {
         var _loc7_:DisplayObject = null;
         var _loc6_:MGlowLabel = new MGlowLabel();
         _loc6_.adjustContent = false;
         _loc6_.align = "right";
         _loc6_.setPosition(param2,param3);
         _loc6_.setSize(param4,20);
         _loc6_.htmlText = param1;
         this._rightBg.addChild(_loc6_);
         if(param5)
         {
            _loc7_ = new UISwfMovieClipAgent("UISwf_RankWindow_Line",true).mcIgnoreLoading;
            _loc7_.x = 2;
            _loc7_.y = param3 + 24;
            _loc7_.width = this._rightBg.width;
            this._rightBg.addChild(_loc7_);
         }
         return _loc6_;
      }
      
      private function duiHuanHandler(param1:MouseEvent) : void
      {
         this._muyeManager.openRongYuShop();
      }
      
      private function onRemoveHand(param1:Event) : void
      {
         API.customHander.removeTick(this._myImgChar);
      }
      
      private function createListLable(param1:String, param2:Point, param3:Number, param4:Boolean = true) : MGlowLabel
      {
         var _loc6_:DisplayObject = null;
         var _loc5_:MGlowLabel = new MGlowLabel();
         _loc5_.adjustContent = false;
         _loc5_.color = UIConfig.UI_WHITE;
         _loc5_.align = "center";
         _loc5_.setPosition(param2.x,param2.y);
         _loc5_.setSize(param3,20);
         _loc5_.htmlText = param1;
         if(param4)
         {
            _loc6_ = new TableSeparatorLineF();
            _loc6_.x = param2.x + param3;
            _loc6_.y = param2.y + 2;
            this._zyBg.addChild(_loc6_);
         }
         return _loc5_;
      }
      
      private function onAddStageHand(param1:Event) : void
      {
         API.customHander.addTick(this._myImgChar);
      }
      
      private function setImgChar(param1:int) : void
      {
         this._myImgChar = API.characterHandler.getCharAliveLookJustFace(param1) as CharacterSprite;
         this._myImgChar.x = CHAR_WIDTH >> 1;
         this._myImgChar.y = CHAR_HEIGHT - 50;
         this._myImgChar.addEventListener(Event.ADDED_TO_STAGE,this.onAddStageHand);
         this._myImgChar.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveHand);
         this._charBg.addChild(this._myImgChar);
      }
   }
}

