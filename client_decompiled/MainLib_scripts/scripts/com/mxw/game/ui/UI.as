package com.mxw.game.ui
{
   import com.mxw.common.API;
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.data.GuaJiSettingInfoData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.data.skills.PetSkillConst;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.config.SysCfg;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.CharacterCreateInfo;
   import com.mxw.data.CharacterStats;
   import com.mxw.data.CocoStatItem;
   import com.mxw.data.CocoStatItemList;
   import com.mxw.data.Int32List;
   import com.mxw.data.chat.ChatMessage;
   import com.mxw.data.chat.ChatMessageType;
   import com.mxw.data.chat.MessagePosition;
   import com.mxw.data.enums.BeginUIEffectType;
   import com.mxw.data.enums.CocoStatType;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.data.item.IItem;
   import com.mxw.data.npc.NPCTalkCmdType;
   import com.mxw.data.party.PartyCharacter;
   import com.mxw.data.party.PartyStatus;
   import com.mxw.data.shop.ShopConfirmInfo;
   import com.mxw.data.shop.ShopItemList;
   import com.mxw.game.client.Client;
   import com.mxw.game.client.DataCenter;
   import com.mxw.game.world.World;
   import com.mxw.game.world.handlers.CharacterHandler;
   import com.mxw.game.world.handlers.GuajiHandler;
   import com.mxw.game.world.handlers.HealHandler;
   import com.mxw.game.world.handlers.PetHandler;
   import com.mxw.game.world.handlers.SkillHandler;
   import com.mxw.game.world.handlers.WaiGuaHandler;
   import com.mxw.net.client.enums.LoginFailureReason;
   import com.mxw.roles.Character;
   import com.mxw.roles.Pet;
   import com.mxw.roles.controllers.PetController;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.uifl.UIClass;
   import com.mxw.uifl.UIMain2;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.buddy.BuddyFactory;
   import com.mxw.uifl.chat.ChatType;
   import com.mxw.uifl.chat.NoticeMidWindow;
   import com.mxw.uifl.chat.NoticePlayInfoWindow;
   import com.mxw.uifl.controls.MessageTipPane;
   import com.mxw.uifl.controls.MessageTipPane2;
   import com.mxw.uifl.controls.juedou.JueDouManager;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.controls.muyedazhan.MuYeDaZhanManager;
   import com.mxw.uifl.controls.pvp.PvpManager;
   import com.mxw.uifl.controls.worldMap.WorldMap2;
   import com.mxw.uifl.events.ActivityWindowEvent;
   import com.mxw.uifl.events.BiGuanWindowEvent;
   import com.mxw.uifl.events.CashShopWindowEvent;
   import com.mxw.uifl.events.ChangeChannelFrameEvent;
   import com.mxw.uifl.events.CharWindowEvent;
   import com.mxw.uifl.events.CharactorEvent;
   import com.mxw.uifl.events.ChatEvent;
   import com.mxw.uifl.events.CopyWindowEvent;
   import com.mxw.uifl.events.DistilZQWindowEvent;
   import com.mxw.uifl.events.EfforDesignationWindowEvent;
   import com.mxw.uifl.events.FriendPaneEvent;
   import com.mxw.uifl.events.GuaJiEvent;
   import com.mxw.uifl.events.GuwanshoujiWindowEvent;
   import com.mxw.uifl.events.ItemEvent;
   import com.mxw.uifl.events.KeyboardFrameEvent;
   import com.mxw.uifl.events.PKEvent;
   import com.mxw.uifl.events.PrizeCodeWidnowEvent;
   import com.mxw.uifl.events.PrizeWindowEvent;
   import com.mxw.uifl.events.QuestItemHandWindowEvent;
   import com.mxw.uifl.events.RankWindowEvent;
   import com.mxw.uifl.events.ReliveEvent;
   import com.mxw.uifl.events.RemitMapWindowEvent;
   import com.mxw.uifl.events.SelectPlayerWindowEvent;
   import com.mxw.uifl.events.ShopWindowEvent;
   import com.mxw.uifl.events.ShortcutColumnEvent;
   import com.mxw.uifl.events.ShuangxiuWindowEvent;
   import com.mxw.uifl.events.SkillWindowEvent;
   import com.mxw.uifl.events.StallEvent;
   import com.mxw.uifl.events.StorageWindowEvent;
   import com.mxw.uifl.events.SuccessWindowEvent;
   import com.mxw.uifl.events.TradeWindowEvent;
   import com.mxw.uifl.events.TreasureBoxWindowEvent;
   import com.mxw.uifl.events.TroopWindowEvent;
   import com.mxw.uifl.events.WangBossWindowEvent;
   import com.mxw.uifl.events.WashPointWindowEvent;
   import com.mxw.uifl.events.XinfaWindowEvent;
   import com.mxw.uifl.keyboard.ShortCutFacotry;
   import com.mxw.uifl.quest.QuestDataManager;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.SecurityErrorEvent;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   import flash.net.URLRequestMethod;
   import flash.utils.Dictionary;
   import flash.utils.clearTimeout;
   import flash.utils.getTimer;
   import flash.utils.setTimeout;
   
   public class UI
   {
      
      private var _uiClass:UIClass;
      
      private var _dialog:MDialog;
      
      public var content:UIMain2;
      
      private var lastTipTime:Number = 0;
      
      private var lastTipText:String = "";
      
      private var timeId:uint;
      
      private var gapTime:int = 1000;
      
      private var __id:int;
      
      private var tips:Array = [];
      
      private var _tempTimeId:int;
      
      private var colors:Array = [];
      
      private var _crtPartyStatus:PartyStatus = null;
      
      private var tempSaveConfirmPortalId:int = -2147483648;
      
      private var tempSaveConfirmPortalDialog:MDialog;
      
      private var tempSaveConfirmPortalTimeoutId:uint;
      
      public var specialWindowOpen:int;
      
      public function UI()
      {
         super();
         this.init();
      }
      
      public static function getInstance() : UI
      {
         return InstanceManager.createSingletonInstance(UI);
      }
      
      public function sureToTroopWindowInvite(param1:*) : void
      {
         var _loc2_:DataCenter = DataCenter.getInstance();
         if(_loc2_.isInTroop(_loc2_.stats.id) && _loc2_.stats.id != _loc2_.partyStatus.leaderId && _loc2_.isInTroopByName(param1.charName))
         {
            this.addNotice(LangUtil.get("TROOP_INVITE_PROMPT_1"));
         }
         else if(_loc2_.isInTroopByName(param1.charName))
         {
            this.addNotice(LangUtil.get("TROOP_INVITE_PROMPT_2"));
         }
         else if(_loc2_.partyStatus && _loc2_.partyStatus.partyCharacters && _loc2_.partyStatus.partyCharacters.length >= 6)
         {
            this.addNotice(LangUtil.get("TROOP_INVITE_PROMPT_3"));
         }
         else
         {
            Client.getInstance().requestInvite(param1.charName);
         }
      }
      
      private function onSaveKeyboard(param1:*) : void
      {
         DataCenter.getInstance().keyMap = param1.newData;
         this.content.menuPane.setToolTip(param1.newData);
         CharacterConfig.getInstance().updateKeyData(param1.newData);
         CharacterConfig.getInstance().activeKeyScheme = param1.schemeIndex;
         CharacterConfig.getInstance().synch();
         Client.getInstance().requestKeyChange(param1.newData);
         if(API.player)
         {
            API.player.initCombo();
         }
      }
      
      private function onBiguanRequestCashItemInfo(param1:CashShopWindowEvent) : void
      {
         if(Config.FORBID_XIAOFEI)
         {
            API.ui.addNotice(CN.ZAN_SHI_WEI_KAI_FANG);
            return;
         }
         Client.getInstance().requestCashItemInfo(param1.id,0);
      }
      
      private function onIdentify(param1:ItemEvent) : void
      {
      }
      
      private function lingjiang(param1:SuccessWindowEvent) : void
      {
         Client.getInstance().requestFudaiGain();
      }
      
      public function viewStall(param1:int) : void
      {
         Client.getInstance().requestStallOpen(param1);
      }
      
      private function onDoubleUnEquipItem(param1:*) : void
      {
         Client.getInstance().requestUnequipItem(param1.src,param1.dst);
      }
      
      private function xunBaoKaishi(param1:TreasureBoxWindowEvent) : void
      {
         Client.getInstance().requestBaoxiangStart();
      }
      
      private function onSaveMoney(param1:StorageWindowEvent) : void
      {
         Client.getInstance().requestStorageStoreMoney(param1.money);
      }
      
      public function onConfirmDistributePoints(param1:*) : void
      {
         var _loc2_:CocoStatItemList = DataCenter.getInstance().createAutoDistributeTable();
         Client.getInstance().requestDistributeAutoAp(_loc2_);
      }
      
      private function onSearchPlayer(param1:SelectPlayerWindowEvent) : void
      {
         Client.getInstance().requestCharSearch(param1.searchType,param1.playerName);
      }
      
      public function alertInfo(param1:String) : void
      {
         if(Boolean(this._dialog) && this._dialog.messege == param1)
         {
            PopUpMananger.removeWindow(this._dialog);
         }
         this._dialog = MDialog.showMessageDialog(param1,PopUpMananger.stage);
      }
      
      private function onTradeInvite(param1:*) : void
      {
         if(param1.charId != DataCenter.getInstance().stats.id && param1.myType == TradeWindowEvent.JIAOYI_TYPE)
         {
            Client.getInstance().requestInviteTrade(param1.charId);
         }
      }
      
      private function onCharWindowCnfirmDistribute(param1:*) : void
      {
         var _loc2_:CocoStatItemList = new CocoStatItemList();
         var _loc3_:CocoStatItem = new CocoStatItem();
         _loc3_.type = CocoStatType.AP_PHY;
         _loc3_.value = param1.distributeData["luck"];
         _loc2_.push(_loc3_);
         _loc3_ = new CocoStatItem();
         _loc3_.type = CocoStatType.AP_ATK;
         _loc3_.value = param1.distributeData["strength"];
         _loc2_.push(_loc3_);
         _loc3_ = new CocoStatItem();
         _loc3_.type = CocoStatType.AP_DEX;
         _loc3_.value = param1.distributeData["intelligence"];
         _loc2_.push(_loc3_);
         _loc3_ = new CocoStatItem();
         _loc3_.type = CocoStatType.AP_DEF;
         _loc3_.value = param1.distributeData["dexterity"];
         _loc2_.push(_loc3_);
         Client.getInstance().requestDistributeAutoAp(_loc2_);
         this.content.setDOShow(UIConfig.CHAR_WINDOW_F,false);
      }
      
      public function onChatMessage(param1:ChatMessage) : void
      {
         var _loc2_:String = null;
         var _loc3_:Character = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         if(param1)
         {
            switch(param1.msgType)
            {
               case ChatMessageType.SYSTEM:
                  _loc2_ = ChatType.SYSTEM;
                  break;
               case ChatMessageType.NOTICE:
                  _loc2_ = ChatType.NOTICE;
                  break;
               case ChatMessageType.GENERAL:
                  _loc2_ = ChatType.PUTONG;
                  break;
               case ChatMessageType.WHISPER:
                  _loc2_ = ChatType.WHISPER;
                  break;
               case ChatMessageType.PARTY:
                  _loc2_ = ChatType.DUIWU;
                  break;
               case ChatMessageType.GUILD:
                  _loc2_ = ChatType.BANGPAI;
                  break;
               case ChatMessageType.WORLD:
                  _loc2_ = ChatType.PUBLIC_CHAT;
                  break;
               case ChatMessageType.LABA:
                  _loc2_ = ChatType.SPEAKER;
                  break;
               case ChatMessageType.OFFLINE_PK:
                  _loc2_ = ChatType.NOTICE;
                  PvpManager.getInstance().updateJingJiNotice(param1);
            }
            _loc3_ = API.characterHandler.getCharacter(param1.charId);
            if(param1.charName == API.dataCenter.stats.name)
            {
               _loc4_ = param1.targetId;
            }
            else
            {
               _loc4_ = param1.charId;
            }
            _loc5_ = 0;
            while(_loc5_ < param1.positions.length)
            {
               switch(param1.positions[_loc5_])
               {
                  case MessagePosition.PUB_NOTICE:
                     if(param1.text.indexOf("[JH]") == -1)
                     {
                        this.addScrollAnnounce(param1.text);
                     }
                     else
                     {
                        param1.text = param1.text.replace("[JH]","");
                        this.addChengJIuAnnounce(param1.text);
                     }
                     API.dataCenter.selectInfoWindowNoticeData.push(this.formatMessageNotice(param1.text));
                     if(this.content.selectInfoWindow)
                     {
                        this.content.selectInfoWindow.addNotice(this.formatMessageNotice(param1.text));
                     }
                     break;
                  case MessagePosition.CHENGJIU:
                     this.addChengJIuAnnounce(param1.text);
                     break;
                  case MessagePosition.WHISPER:
                  case MessagePosition.PARTY:
                  case MessagePosition.GUILD:
                  case MessagePosition.WORLD:
                  case MessagePosition.MISC:
                     this.content.chatPane.addMsg(_loc2_,param1.positions[_loc5_],param1.text,param1.charName,param1.charName == DataCenter.getInstance().stats.name,param1.targetName,param1.tag,_loc4_,param1.charType,param1.charLevel);
                     break;
                  case MessagePosition.GENERAL:
                     this.content.chatPane.addMsg(_loc2_,param1.positions[_loc5_],param1.text,param1.charName,param1.charName == DataCenter.getInstance().stats.name,param1.targetName,param1.tag,_loc4_,param1.charType,param1.charLevel);
                     if(_loc3_)
                     {
                        _loc3_.speakWords(param1.text);
                     }
                     break;
                  case MessagePosition.LABA:
                     this.content.chatPane.addMsg(_loc2_,param1.positions[_loc5_],param1.text,param1.charName,param1.charName == DataCenter.getInstance().stats.name,param1.targetName,param1.tag,_loc4_,param1.charType,param1.charLevel);
                     break;
                  case MessagePosition.CHAR_NOTICE:
                     this.addNotice(param1.text,CN.COLOR_MID_PROM,true);
                     break;
                  case MessagePosition.COPY_NOTICE:
                     this.addMidMessageRed(param1.text);
                     break;
                  case MessagePosition.DYNAMIC_INFO:
                     this.content.noticePnl.addNotice("<font color=\"#" + UIConfig.UI_GREEN.toString(16) + "\">" + param1.text + "</font>");
               }
               _loc5_++;
            }
         }
      }
      
      public function showMessageDialog(param1:String, param2:Stage, param3:Function = null, param4:Boolean = true, param5:int = 1, param6:uint = 16577692) : MDialog
      {
         return MDialog.showMessageDialog(param1,param2,param3,param4,param5,param6);
      }
      
      private function onCashShopRequestSearch(param1:*) : void
      {
         Client.getInstance().requestSearchGoods(param1.shopType,param1.name,param1.priceBegin,param1.priceEnd,param1.indexBegin,param1.indexEnd);
      }
      
      private function onDistilZQWindowDistil(param1:DistilZQWindowEvent) : void
      {
         Client.getInstance().requestZhenqidanExtract(param1.data);
      }
      
      private function onRankWindowRequestPetInfo(param1:RankWindowEvent) : void
      {
         Client.getInstance().requestForeignPetInfo(param1.charId,param1.petUid);
      }
      
      private function Card_commitItems(param1:GuwanshoujiWindowEvent) : void
      {
         Client.getInstance().requestCard_commitItems(param1.level,param1.node);
      }
      
      private function onRemitUseMoney(param1:Event) : void
      {
         CharacterHandler.getInstance().exeMovePlayerToMap(true);
         API.guajiHandler.isStart = false;
      }
      
      private function onBiguanGain(param1:BiGuanWindowEvent) : void
      {
         Client.getInstance().requestQueryBiguanGain();
      }
      
      private function onEquipItem(param1:*) : void
      {
         Client.getInstance().requestEquipItem(param1.src,param1.dst);
      }
      
      private function formatDate() : String
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc1_:Date = new Date();
         if(_loc1_.hours < 10)
         {
            _loc2_ = "0" + _loc1_.hours;
         }
         else
         {
            _loc2_ = _loc1_.hours.toString();
         }
         if(_loc1_.minutes < 10)
         {
            _loc3_ = "0" + _loc1_.minutes;
         }
         else
         {
            _loc3_ = _loc1_.minutes.toString();
         }
         if(_loc1_.seconds < 10)
         {
            _loc4_ = "0" + _loc1_.seconds;
         }
         else
         {
            _loc4_ = _loc1_.seconds.toString();
         }
         return _loc2_ + "：" + _loc3_ + "：" + _loc4_;
      }
      
      private function Card_getLevelInfo(param1:GuwanshoujiWindowEvent) : void
      {
         Client.getInstance().requestCard_getLevelInfo(param1.level);
      }
      
      public function updateQuestItem(param1:int) : void
      {
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc2_:Array = QuestDataManager.getInstance().getQuestsWithItem(param1);
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = this.content.questWindow;
            if(_loc4_)
            {
               _loc4_.updateData(_loc3_.questId,_loc3_.require,_loc3_.requireWithPic);
            }
            _loc5_ = int(_loc3_.getItemCount(param1));
            _loc6_ = int(_loc3_.getItemRequireTotal(param1));
            if(_loc5_ <= _loc6_)
            {
               this.addNotice(LangUtil.get("UI_YIHUODE") + StringTool.getItemString(param1) + "  " + _loc5_ + "/" + _loc6_,CN.COLOR_MID_PROM);
            }
         }
      }
      
      private function onCharWindowCreateTroop(param1:*) : void
      {
         Client.getInstance().requestCreateParty();
      }
      
      private function onRankWindowRequestList(param1:RankWindowEvent) : void
      {
         Client.getInstance().requestPaiHangSearch(param1.category,param1.isJiangHu);
      }
      
      private function onTradeDragItem(param1:ItemEvent) : void
      {
         Client.getInstance().requestReomveTradeItem(param1.proxyData.position);
      }
      
      private function onTroopWindowAcceptInvite(param1:*) : void
      {
         if(!this.enoughTroop())
         {
            return;
         }
         Client.getInstance().requestAcceptInvitation(param1.troopId);
      }
      
      public function setTradeItem(param1:*) : void
      {
         param1.count = param1.count == 0 ? 1 : param1.count;
         var _loc2_:ItemData = ItemFactory.createSingleItem(param1.id);
         var _loc3_:int = ItemFactory.getCocoInventoryType(_loc2_.category);
         Client.getInstance().requestSetTradeItem(param1.src,param1.dst);
      }
      
      public function onUseItemByShortCut(param1:int) : void
      {
         var _loc2_:IItem = DataCenter.getInstance().getFirstItemById(param1);
         if(_loc2_)
         {
            this.useItem(ItemFactory.IItem2ItemData(_loc2_));
         }
      }
      
      public function addInventorySlot(param1:*) : void
      {
         var _loc2_:ItemData = ItemFactory.IItem2ItemData(param1.item);
         if(!MathAD.isInRange(_loc2_.position,-99,-50))
         {
            if(this.content.itemFrame.parent)
            {
               this.content.itemFrame.setSingleData(_loc2_);
            }
         }
      }
      
      private function onUseItem(param1:*) : void
      {
         this.useItem(param1.data,param1.useAll);
      }
      
      private function onUseEtcOrCashItem(param1:Object) : void
      {
         var _loc2_:int = int(param1.id / 10000);
         switch(_loc2_)
         {
            case 406:
            case 514:
            case 500:
         }
      }
      
      private function onTroopWindowRefuseInvite(param1:*) : void
      {
         if(!this.enoughTroop())
         {
            return;
         }
         Client.getInstance().requestDenyPartyInvitation(param1.charName);
      }
      
      public function requestResetStrength(param1:int, param2:int) : void
      {
         Client.getInstance().requestResetStrength(param1,param2);
      }
      
      private function onActivityWindowRequestData(param1:ActivityWindowEvent) : void
      {
         if(!this.content.activityWindow)
         {
            Client.getInstance().requestHuoDongPanelList();
         }
         else
         {
            this.content.setDOShow(UIConfig.ACTIVITY_WINDOW,false);
         }
      }
      
      private function onChangeChannelChange(param1:*) : void
      {
         HealHandler.getInstance().requestHealStop(true,false);
         Client.getInstance().requestChangeChannel(param1.channelId);
      }
      
      private function onPrizeWindowGetLoginGift(param1:PrizeWindowEvent) : void
      {
         Client.getInstance().requestGainWeeklyGift(param1.days);
      }
      
      public function onGetItemFromStorage(param1:StorageWindowEvent) : void
      {
         Client.getInstance().requestTakeOutOfStorage(param1.src,param1.dst);
      }
      
      public function addMidMessageRed(param1:String) : void
      {
         NoticeMidWindow.getInstanceCopyRed().addNotice(param1,"#FF0000");
      }
      
      public function clearUiIfChangeMap() : void
      {
         if(WorldMap2.PANNEL_IS_CLOSE)
         {
            WorldMap2.getInstance().destroy();
         }
         this.content.setDOShow(UIConfig.REMIT_COPY_WINDOW_F,false);
         this.content.closeNPCWindow();
         this.content.closeChildWindow();
      }
      
      private function getPrizeByCode(param1:PrizeCodeWidnowEvent) : void
      {
         var _loc2_:String = param1.code;
         if(_loc2_.match(/^(NTS|NYA)/i))
         {
            API.client.requestGiftWithCode(_loc2_);
            return;
         }
         var _loc3_:* = Config.replaceCZObj(Config.Activateurl);
         _loc3_ = _loc3_.replace("${keycode}",_loc2_);
         _loc3_ += "&r=";
         _loc3_ += Math.random();
         var _loc4_:URLLoader = new URLLoader();
         var _loc5_:URLRequest = new URLRequest(_loc3_);
         _loc5_.method = URLRequestMethod.GET;
         _loc4_.addEventListener(Event.COMPLETE,this.onPrideCodeComplete);
         _loc4_.addEventListener(IOErrorEvent.IO_ERROR,this.onPrideCodeError);
         _loc4_.addEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onPrideCodeError);
         _loc4_.load(_loc5_);
      }
      
      public function onStoreItem(param1:StorageWindowEvent) : void
      {
         Client.getInstance().requestStoreInStorage(param1.src,param1.dst);
      }
      
      private function onRemoveLastFriend(param1:*) : void
      {
         Client.getInstance().Friend_requestDeleteRecent(param1.friendId);
      }
      
      private function openXinfaWindow(param1:XinfaWindowEvent) : void
      {
         Client.getInstance().requestXinfaShow();
      }
      
      public function addChengJIuAnnounce(param1:String) : void
      {
         NoticeMidWindow.getInstance().addNotice(param1);
      }
      
      private function onYiwanchengChengjiu(param1:EfforDesignationWindowEvent) : void
      {
         Client.getInstance().requestChengJiuGainedList();
      }
      
      public function confirmTrade(param1:*) : void
      {
         Client.getInstance().requestConfirmTradeComplete();
      }
      
      private function quxiaoShuangxiu(param1:ShuangxiuWindowEvent) : void
      {
         Client.getInstance().requestDoubleHealDeny(param1.partnerId);
      }
      
      public function clickCharacter(param1:int) : void
      {
         Client.getInstance().requestCharFullInfo(param1);
      }
      
      private function onSendShortMsg(param1:*) : void
      {
      }
      
      public function setReplyMpAndHp(param1:Number, param2:Number) : void
      {
         var _loc3_:GuaJiSettingInfoData = CharacterConfig.getInstance();
         if(!_loc3_)
         {
            return;
         }
         _loc3_.auotReplyHpValue = int(param1 * 100);
         _loc3_.auotReplyMpValue = int(param2 * 100);
         API.guajiHandler.percentHP = param1;
         API.guajiHandler.percentMP = param2;
         if(this.content.guajiWindow)
         {
            this.content.guajiWindow.setReplyMpAndHp(param1,param2);
         }
      }
      
      public function setTradeYuanbao(param1:TradeWindowEvent) : void
      {
         Client.getInstance().requestSetTradeCash(param1.coinTrade);
      }
      
      private function onSkillWindowStudy(param1:*) : void
      {
         var _loc2_:int = int(param1.skillId);
         Client.getInstance().requestSkillLearn(_loc2_);
      }
      
      private function onItemSplit(param1:ItemEvent) : void
      {
         Client.getInstance().requestItemSplit(param1.position,param1.splitCount);
      }
      
      public function requestStageUp(param1:int, param2:int, param3:Boolean, param4:Boolean) : void
      {
         Client.getInstance().requestStageUp(param1,param2,param3,param4);
      }
      
      private function onQuestFindNpc(param1:*) : void
      {
         CharacterHandler.getInstance().MovePlayerToMap(StringTool.getNpcLocation(param1.npcId),0,param1.npcId);
         API.guajiHandler.isStart = false;
      }
      
      private function onQuestItemHandWindowCancel(param1:QuestItemHandWindowEvent) : void
      {
         Client.getInstance().requestNPCMoreTalkEx(NPCTalkCmdType.CLOSE,0);
      }
      
      private function onRefreshCashMoney(param1:*) : void
      {
         Client.getInstance().requestCashMoney();
      }
      
      public function resize() : void
      {
         var _loc1_:* = WorldMap2.getInstance();
         _loc1_.x = Config.STAGE_WIDTH - _loc1_.width >> 1;
         _loc1_.y = Config.STAGE_HEIGHT - _loc1_.height >> 1;
         this.content.resize();
      }
      
      private function Card_getNodeInfo(param1:GuwanshoujiWindowEvent) : void
      {
         Client.getInstance().requestCard_getNodeInfo(param1.level,param1.node);
      }
      
      public function addMidMessageYellow(param1:String) : void
      {
         NoticeMidWindow.getInstanceCopyYellow().addNotice(param1);
      }
      
      private function onBackRelive(param1:ReliveEvent) : void
      {
         Client.getInstance().requestReviveToReturnMap();
      }
      
      public function qusetClickText(param1:int, param2:int, param3:int = 0) : void
      {
         switch(param1)
         {
            case 1:
               API.guajiHandler.isStart = false;
               API.targetHandler.toAttackAnemy = false;
               API.characterHandler.MovePlayerToMap(param2);
               break;
            case 2:
               API.guajiHandler.isStart = false;
               API.targetHandler.toAttackAnemy = false;
               API.guajiHandler.lockAutoMobId = param2;
               API.guajiHandler.lockAutoMapId = param3;
               API.characterHandler.MovePlayerToMob(param3,param2);
               break;
            case 3:
               if(Boolean(World.getInstance().player.currFoothold) && [MovementAction.ATTACK,MovementAction.stab1,MovementAction.stab2,MovementAction.stab3].indexOf(API.player.movementAction) != -1)
               {
                  World.getInstance().player.movementAction = MovementAction.STAND;
               }
               API.guajiHandler.isStart = false;
               API.targetHandler.toAttackAnemy = false;
               API.characterHandler.MovePlayerToNpc(param2);
         }
      }
      
      private function onFriendWindowRefuseAdd(param1:*) : void
      {
      }
      
      private function onTroopWindowAcceptApply(param1:*) : void
      {
         if(!this.enoughTroop())
         {
            return;
         }
         Client.getInstance().requestAcceptPartyApplication(DataCenter.getInstance().partyStatus.partyId,param1.charName);
      }
      
      private function onStallGetPage(param1:StallEvent) : void
      {
         if(param1.data.searchKey)
         {
            Client.getInstance().requestStallSearch(param1.data.quickKey,param1.data.searchKey,param1.data.startIndex,param1.data.endIndex);
         }
         else
         {
            Client.getInstance().requestStallList(param1.data.startIndex,param1.data.endIndex);
         }
      }
      
      private function onStallDownshelf(param1:StallEvent) : void
      {
         Client.getInstance().requestStallRemoveFromStall(int(param1.data));
      }
      
      private function __confirmShowPortal(param1:int) : void
      {
         this.sendPortalPanelConfirm(param1 == 1);
      }
      
      private function sendPortalPanelConfirm(param1:Boolean) : void
      {
         clearTimeout(this.tempSaveConfirmPortalTimeoutId);
         API.gameKey.setKeyControl(-1,0);
         this.tempSaveConfirmPortalDialog = null;
         if(this.tempSaveConfirmPortalId != int.MIN_VALUE)
         {
            API.client.requestConformPortalPanel(this.tempSaveConfirmPortalId,param1);
         }
         this.tempSaveConfirmPortalId = int.MIN_VALUE;
      }
      
      public function setTargetWindowHp(param1:int) : void
      {
         this.content.detailsWindow.updateHpBy(param1);
      }
      
      public function onBreakTroop(param1:*) : void
      {
         if(!this.enoughTroop())
         {
            return;
         }
         Client.getInstance().requestDisbandParty();
      }
      
      private function onRankWindowRequestCharInfo(param1:RankWindowEvent) : void
      {
         Client.getInstance().requestCharSimpleInfo(param1.charId);
      }
      
      public function addNotice(param1:String, param2:String = "#ffff00", param3:Boolean = false) : void
      {
         if(param1 == this.lastTipText && getTimer() - this.lastTipTime < this.gapTime * 2)
         {
            return;
         }
         if(this.tips.indexOf(param1) >= 0)
         {
            return;
         }
         if(getTimer() - this.lastTipTime < this.gapTime && param3)
         {
            this.tips.push(param1);
            this.colors.push(param2);
         }
         else
         {
            this.addNoticeImmidate(param1,param2);
         }
      }
      
      private function onAddBlack(param1:*) : void
      {
         Client.getInstance().Friend_requestBanFriend(param1.friendId);
      }
      
      public function exitTrade(param1:*) : void
      {
         Client.getInstance().requestExitTrade();
      }
      
      public function showBeginnerEffect(param1:int) : void
      {
         switch(param1)
         {
            case BeginUIEffectType.SEARCH_NPC:
            case BeginUIEffectType.MOB_TASK:
               this.content.questTrackerWindow.showGuide(param1);
               break;
            case BeginUIEffectType.FINISH_TASK:
            case BeginUIEffectType.ACCEPT_TASK:
            case BeginUIEffectType.TASK_TALK:
               this.content.showQuestDialogGuide(param1);
               break;
            case BeginUIEffectType.TASK_DETAIL:
            case BeginUIEffectType.FIRST_PICKUP:
               break;
            case BeginUIEffectType.NPC_SHOP:
               if(this.content.shopWindow)
               {
                  this.content.shopWindow.showGuide(param1);
               }
               break;
            case BeginUIEffectType.FIRST_ATTACK:
               break;
            case BeginUIEffectType.FIRST_DROP:
               this.content.showMessageTipPane2(10);
         }
      }
      
      private function onShortcutColumnSetPetDefaultSkill(param1:*) : void
      {
         var _loc2_:Pet = null;
         var _loc3_:int = 0;
         if(param1.skillId == PetSkillConst.cureHp || param1.skillId == PetSkillConst.cureMp)
         {
            _loc2_ = PetHandler.getInstance().myPet;
            if(Boolean(_loc2_) && _loc2_.controller is PetController)
            {
               _loc3_ = PetHandler.getInstance().myPet.curSkillID;
               PetHandler.getInstance().myPet.curSkillID = param1.skillId;
               (_loc2_.controller as PetController).fireTo(API.player);
               PetHandler.getInstance().myPet.curSkillID = _loc3_;
            }
         }
         else
         {
            _loc2_ = PetHandler.getInstance().myPet;
            if(_loc2_)
            {
               _loc2_.curSkillID = param1.skillId;
            }
            this.content.menuPane.setDefaultSkill(KeyDef.KEY_TYPE_PET_SKILL,param1.skillId);
         }
      }
      
      public function setTargetWindowMaxHp(param1:int, param2:int) : void
      {
         this.content.detailsWindow.setHp(param1,param2);
      }
      
      private function onClearPack(param1:ItemEvent) : void
      {
         Client.getInstance().requestItemSort(0);
      }
      
      public function lockTrade(param1:TradeWindowEvent) : void
      {
         Client.getInstance().requestLockTrade();
      }
      
      private function onBiguanGainLingqu(param1:BiGuanWindowEvent) : void
      {
         Client.getInstance().requestBiguan(param1.useDouble);
      }
      
      public function requestMergeStone(param1:int) : void
      {
         Client.getInstance().requestMergeStone(param1);
      }
      
      public function requestMergeStoneLucky(param1:int, param2:int) : void
      {
         Client.getInstance().requestMergeStoneLucky(param1,param2);
      }
      
      private function onHideChengjiu(param1:EfforDesignationWindowEvent) : void
      {
         Client.getInstance().requestChengJiuHideTitle();
      }
      
      private function onAddFameHand(param1:*) : void
      {
         var _loc2_:Object = param1.data;
         Client.getInstance().requestAddFame(int(param1.data));
      }
      
      public function formatMessageNotice(param1:String) : String
      {
         return "<font color=\"#ffffff\">" + "【" + this.formatDate() + "】 " + param1 + "</font>";
      }
      
      private function onPrepareSkill(param1:Event) : void
      {
         var _loc2_:int = 2121001;
         var _loc3_:int = World.getInstance().player.objectId;
         var _loc4_:int = 1;
      }
      
      private function onGuajiStart(param1:GuaJiEvent) : void
      {
         CharacterConfig.getInstance().updateGuaji(param1.settingInfo);
         CharacterConfig.getInstance().synch();
         GuajiHandler.getInstance().isStart = true;
      }
      
      private function init(param1:Event = null) : void
      {
         this.content = new UIMain2();
         EventManager.addEventListener(ItemEvent.CHAR_WINDOW_USE,this.onUseItem);
         EventManager.addEventListener(CharWindowEvent.UNEQUIP,this.onDoubleUnEquipItem);
         EventManager.addEventListener(CharWindowEvent.CONFIRM_DISTRIBUTE,this.onCharWindowCnfirmDistribute);
         EventManager.addEventListener(CharactorEvent.SIGN_IN,this.signIn);
         EventManager.addEventListener(SkillWindowEvent.STUDY,this.onSkillWindowStudy);
         EventManager.addEventListener(SkillWindowEvent.UPGRADE,this.onSkillWindowUpgrade);
         EventManager.addEventListener(ItemEvent.USE,this.onUseItem);
         EventManager.addEventListener(ItemEvent.ITEM_DRAG,this.onDragItem);
         EventManager.addEventListener(ItemEvent.CLEAR_PACK,this.onClearPack);
         EventManager.addEventListener(ItemEvent.UNEQUIP,this.onUnEquipItem);
         EventManager.addEventListener(ItemEvent.USE_FUDAI,this.onFudai);
         EventManager.addEventListener(ItemEvent.ITEM_ACTIVE,this.onCashShopExtendBag);
         EventManager.addEventListener(ItemEvent.ITEM_SPLIT,this.onItemSplit);
         EventManager.addEventListener(ItemEvent.ITEM_DROP,this.onItmeDestroy);
         this.content.addEventListener(ItemEvent.ITEM_DROP,this.onDropItem,false,0,true);
         this.content.chatPane.addEventListener(ChatEvent.CHAT_TEXT,this.onSendChatText,false,0,true);
         EventManager.addEventListener(KeyboardFrameEvent.SAVE_DATA,this.onSaveKeyboard);
         EventManager.addEventListener(ShortcutColumnEvent.DRAG_SHORTCUT_KEY,this.onChangeShortcut);
         EventManager.addEventListener(ShortcutColumnEvent.SET_DEFAULT_SKILL,this.onShortcutColumnSetDefaultSkill);
         EventManager.addEventListener(ShortcutColumnEvent.SET_PET_DEFAULT_SKILL,this.onShortcutColumnSetPetDefaultSkill);
         EventManager.addEventListener(ShopWindowEvent.BUY_ITEM,this.onShopBuyItems);
         EventManager.addEventListener(ShopWindowEvent.SELL_ITEM,this.onShopSellItems);
         EventManager.addEventListener(ShopWindowEvent.ETC_XIULI,this.onShopEtcXiuli);
         EventManager.addEventListener(StorageWindowEvent.ITEM_ACTIVE,this.onStoreItemActive);
         EventManager.addEventListener(StorageWindowEvent.ITEM_MOVE,this.onStoreItemMove);
         EventManager.addEventListener(StorageWindowEvent.ITEM_SAVE,this.onStoreItem);
         EventManager.addEventListener(StorageWindowEvent.ITEM_PLY,this.onGetItemFromStorage);
         EventManager.addEventListener(StorageWindowEvent.MONEY_SAVE,this.onSaveMoney);
         EventManager.addEventListener(StorageWindowEvent.MONEY_PLY,this.onPlyMoney);
         EventManager.addEventListener(StorageWindowEvent.CLEAR_PACK,this.onClearPackStorage);
         EventManager.addEventListener(StorageWindowEvent.ITEM_DROP,this.onClearDropStorage);
         EventManager.addEventListener(TroopWindowEvent.CREATE_TROOP,this.onTroopWindowCreateTroop);
         EventManager.addEventListener(TroopWindowEvent.INVITE,this.onTroopWindowInvite);
         EventManager.addEventListener(TroopWindowEvent.ACCEPT_INVITE,this.onTroopWindowAcceptInvite);
         EventManager.addEventListener(TroopWindowEvent.REFUSE_INVITE,this.onTroopWindowRefuseInvite);
         EventManager.addEventListener(TroopWindowEvent.QUIT,this.onTroopWindowQuit);
         EventManager.addEventListener(TroopWindowEvent.KICK,this.onTroopWindowKick);
         EventManager.addEventListener(TroopWindowEvent.CHANGE_CAPTAIN,this.onTroopWindowChangeCaptain);
         EventManager.addEventListener(TroopWindowEvent.SAVE_MANIFESTO,this.onTroopWindowSaveManifesto);
         EventManager.addEventListener(TroopWindowEvent.REQUEST_NEAR_TROOPS,this.onTroopWindowRequestNearTroops);
         EventManager.addEventListener(TroopWindowEvent.APPLY_TROOP,this.onTroopWindowApplyTroop);
         EventManager.addEventListener(TroopWindowEvent.ACCEPT_APPLY,this.onTroopWindowAcceptApply);
         EventManager.addEventListener(TroopWindowEvent.REFUSE_APPLY,this.onTroopWindowRefuseApply);
         EventManager.addEventListener(TroopWindowEvent.REQUEST_NEAR_CHARS,this.onTroopWindowRequestNearChars);
         EventManager.addEventListener(TradeWindowEvent.TRADE_INVITE,this.onTradeInvite);
         EventManager.addEventListener(TradeWindowEvent.ITEM_DRAG,this.setTradeItem);
         EventManager.addEventListener(TradeWindowEvent.LOCK_TRADE,this.lockTrade);
         EventManager.addEventListener(TradeWindowEvent.CANCEL_TRADE,this.exitTrade);
         EventManager.addEventListener(TradeWindowEvent.CERTAIN_TRADE,this.confirmTrade);
         EventManager.addEventListener(TradeWindowEvent.COIN_NUMBER,this.setTradeGold);
         EventManager.addEventListener(TradeWindowEvent.YUANBAO_NUMBER,this.setTradeYuanbao);
         EventManager.addEventListener(TradeWindowEvent.SHANGJIA_PET,this.setTradePet);
         EventManager.addEventListener(SelectPlayerWindowEvent.SELECT_PLAYER,this.onSearchPlayer);
         EventManager.addEventListener(FriendPaneEvent.ADD_FRIEND,this.onAddFriend);
         EventManager.addEventListener(FriendPaneEvent.REMOVE_FRIEND,this.onRemoveFriend);
         EventManager.addEventListener(FriendPaneEvent.DELLAST_FRIEND,this.onRemoveLastFriend);
         EventManager.addEventListener(FriendPaneEvent.BLACK_FRIEND,this.onAddBlack);
         EventManager.addEventListener(FriendPaneEvent.BLACK_ADD,this.onAddBlack);
         EventManager.addEventListener(FriendPaneEvent.DEL_FROM_LIST,this.onDelBlack);
         EventManager.addEventListener(FriendPaneEvent.ACCEPT_ADD,this.onFriendWindowAcceptAdd);
         EventManager.addEventListener(FriendPaneEvent.REFUSE_ADD,this.onFriendWindowRefuseAdd);
         EventManager.addEventListener(TradeWindowEvent.ACCEPT_INVITE,this.onTradeWindowAcceptInvite);
         EventManager.addEventListener(TradeWindowEvent.REFUSE_INVITE,this.onTradeWindowRefuseInvite);
         EventManager.addEventListener(CashShopWindowEvent.REQUEST_ITEM_LIST,this.onCashShopRequestItemList);
         EventManager.addEventListener(CashShopWindowEvent.REQUEST_SEARCH,this.onCashShopRequestSearch);
         EventManager.addEventListener(CashShopWindowEvent.BUY_FROM_LIST,this.onCashShopBuyFormList);
         EventManager.addEventListener(CashShopWindowEvent.BT_CHECK,this.onRefreshCashMoney);
         EventManager.addEventListener(RemitMapWindowEvent.TO_USE_MONEY,this.onRemitUseMoney);
         EventManager.addEventListener(RemitMapWindowEvent.TO_WALK,this.onRemitToWalk);
         EventManager.addEventListener(ChangeChannelFrameEvent.CHANGE_CHANNEL,this.onChangeChannelChange);
         EventManager.addEventListener(ReliveEvent.BACK_RELIVE,this.onBackRelive);
         EventManager.addEventListener(ReliveEvent.ORIGIN_RELIVE,this.onOriginRelive);
         EventManager.addEventListener(StallEvent.STALL_DOWN_SHELF,this.onStallDownshelf);
         EventManager.addEventListener(StallEvent.STALL_MODIFY,this.onStallModify);
         EventManager.addEventListener(StallEvent.STALL_GET_PAGE,this.onStallGetPage);
         EventManager.addEventListener(BiGuanWindowEvent.BIGUAN_GAIN,this.onBiguanGain);
         EventManager.addEventListener(BiGuanWindowEvent.BIGUAN_GAIN_LINGQU,this.onBiguanGainLingqu);
         EventManager.addEventListener(CashShopWindowEvent.REQUEST_CASH_ITEM_INFO,this.onBiguanRequestCashItemInfo);
         EventManager.addEventListener(SuccessWindowEvent.SUCCESS_START,this.kaishiYaojiang);
         EventManager.addEventListener(SuccessWindowEvent.SUCCESS_TAKE,this.lingjiang);
         EventManager.addEventListener(TreasureBoxWindowEvent.START,this.xunBaoKaishi);
         EventManager.addEventListener(TreasureBoxWindowEvent.LING_QU,this.lingQuBaobei);
         EventManager.addEventListener(TreasureBoxWindowEvent.XIANSHI_BAOBEI,this.xinshiBaobei);
         EventManager.addEventListener(TreasureBoxWindowEvent.XUNBAO,this.xunBao);
         EventManager.addEventListener(XinfaWindowEvent.XINFA_XIULIAN_OK,this.xiulianXinfa);
         EventManager.addEventListener(XinfaWindowEvent.XINFA_DAKAI,this.openXinfaWindow);
         EventManager.addEventListener(ShuangxiuWindowEvent.DAKAI_SHUANGXIU_WINDOW,this.openShuangxiuWindow);
         EventManager.addEventListener(ShuangxiuWindowEvent.KAISHI_SHUANGXIU,this.kaishiShuangxiu);
         EventManager.addEventListener(ShuangxiuWindowEvent.TONGYI_SHUANGXIU,this.tongyiShuangxiu);
         EventManager.addEventListener(ShuangxiuWindowEvent.QUXIAO_SHUANGXIU,this.quxiaoShuangxiu);
         EventManager.addEventListener(GuaJiEvent.START_GUAJI,this.onGuajiStart);
         EventManager.addEventListener(GuaJiEvent.STOP_GUAJI,this.onGuajiStop);
         EventManager.addEventListener(WashPointWindowEvent.CONFIRM,this.onWashPoint);
         EventManager.addEventListener(PrizeWindowEvent.GET_VIEW_GIFT,this.onPrizeWindowGetViewGift);
         EventManager.addEventListener(PrizeWindowEvent.REQUEST_QUERY_ACTIVITY,this.onPrizeRequestQueryActivity);
         EventManager.addEventListener(PrizeWindowEvent.GET_ACTIVITY,this.onPrizeWindowGetActivity);
         EventManager.addEventListener(PrizeWindowEvent.GET_LOGIN_GIFT,this.onPrizeWindowGetLoginGift);
         EventManager.addEventListener(PrizeWindowEvent.GET_ONLINE_GIFT,this.onPrizeWindowGetOnlineGift);
         EventManager.addEventListener(PrizeWindowEvent.QUERY_ONLINE_GIFT,this.onPrizeWindowQueryonlineGift);
         EventManager.addEventListener(RankWindowEvent.REQUEST_LIST,this.onRankWindowRequestList);
         EventManager.addEventListener(RankWindowEvent.REQUEST_CHAR_SIMPLE_INFO,this.onRankWindowRequestCharInfo);
         EventManager.addEventListener(RankWindowEvent.REQUEST_FOREIGN_PET_INFO,this.onRankWindowRequestPetInfo);
         EventManager.addEventListener(EfforDesignationWindowEvent.SEARCH_EFFOR,this.onChengjiu);
         EventManager.addEventListener(EfforDesignationWindowEvent.YIWANCHENG_EFFOR,this.onYiwanchengChengjiu);
         EventManager.addEventListener(EfforDesignationWindowEvent.USE_DESIGNATION,this.onUseChengjiu);
         EventManager.addEventListener(EfforDesignationWindowEvent.HIDE_DESIGNATION,this.onHideChengjiu);
         EventManager.addEventListener(CopyWindowEvent.OPEN_COPY,this.onOpenCopy);
         EventManager.addEventListener(CopyWindowEvent.COMEIN_COPY,this.onComeinCopy);
         EventManager.addEventListener(CopyWindowEvent.COMEIN_COPY_BAILIAN,this.onComeinCopyBailian);
         EventManager.addEventListener(CopyWindowEvent.AGREE_COPY,this.onAgreeCopy);
         EventManager.addEventListener(WangBossWindowEvent.REQUEST_DATA,this.onWangBossWindowRequestData);
         EventManager.addEventListener(ActivityWindowEvent.REQUEST_DATA,this.onActivityWindowRequestData);
         EventManager.addEventListener(QuestItemHandWindowEvent.HAND,this.onQuestItemHandWindowHand);
         EventManager.addEventListener(QuestItemHandWindowEvent.CANCEL,this.onQuestItemHandWindowCancel);
         EventManager.addEventListener(DistilZQWindowEvent.DISTIL,this.onDistilZQWindowDistil);
         EventManager.addEventListener(GuwanshoujiWindowEvent.LEVELINFO,this.Card_getLevelInfo);
         EventManager.addEventListener(GuwanshoujiWindowEvent.NODEINFO,this.Card_getNodeInfo);
         EventManager.addEventListener(GuwanshoujiWindowEvent.COMMITITEM,this.Card_commitItems);
         EventManager.addEventListener(GuwanshoujiWindowEvent.GAIN,this.Card_gain);
         EventManager.addEventListener(PrizeCodeWidnowEvent.GET_PRIZE_BY_CODE,this.getPrizeByCode);
         EventManager.addEventListener(PKEvent.CHANGE_MODE,this.onChangePKMode);
      }
      
      public function setShenqiItemsData(param1:Array) : void
      {
         if(this.content.charWindow)
         {
            this.content.charWindow.setEquipShenQiData(param1);
         }
      }
      
      public function requestInlay(param1:int, param2:int) : void
      {
         Client.getInstance().requestInlay(param1,param2);
      }
      
      private function onItmeDestroy(param1:ItemEvent) : void
      {
         Client.getInstance().requestDropItem(param1.category,param1.src,param1.dropCount);
      }
      
      private function onWashPoint(param1:WashPointWindowEvent) : void
      {
         Client.getInstance().requestRewashAp(param1.apAtk,param1.apDef,param1.apDex,param1.apPhy);
      }
      
      private function onStallModify(param1:StallEvent) : void
      {
         Client.getInstance().requestStallRename(API.dataCenter.stats.id,param1.data as String);
      }
      
      private function onChengjiu(param1:EfforDesignationWindowEvent) : void
      {
         Client.getInstance().requestChengJiuSearch(param1.tabid,param1.startIndex,param1.endIndex,param1._tyep);
      }
      
      public function clickPlayerShop(param1:int) : void
      {
         DataCenter.getInstance().curPlayerShopId = param1;
         Client.getInstance().requestVisitPlayerShop(param1);
      }
      
      private function onAgreeCopy(param1:CopyWindowEvent) : void
      {
         Client.getInstance().requestCopy_conform(param1.agree);
      }
      
      public function onQuitTroop(param1:*) : void
      {
         if(!this.enoughTroop())
         {
            return;
         }
         Client.getInstance().requestLeaveParty();
      }
      
      public function sendTradeMsg(param1:*) : void
      {
         Client.getInstance().requestChatInTrade(param1.msg);
      }
      
      private function tongyiShuangxiu(param1:ShuangxiuWindowEvent) : void
      {
         API.targetHandler.clear();
         Client.getInstance().requestDoubleHealAccept(param1.partnerId);
      }
      
      private function onCashShopRequestItemList(param1:*) : void
      {
         Client.getInstance().requestShowCategoryGoods(param1.shopType,param1.categoryId,param1.indexBegin,param1.indexEnd);
      }
      
      public function confirmShopTransaction(param1:ShopConfirmInfo) : void
      {
         switch(param1.code)
         {
            case ShopConfirmInfo.INVENTORY_FULL:
               this.alertInfo(CN.INVENTORY_FULL);
               break;
            case ShopConfirmInfo.NO_ENOUGH_MONEY:
               this.alertInfo(CN.NO_ENOUGH_MONEY);
               break;
            case ShopConfirmInfo.SHOP_ERROR:
               this.content.showShopWindow(false);
               break;
            case ShopConfirmInfo.SLOT_FULL:
               this.alertInfo(CN.SLOT_FULL);
               break;
            case ShopConfirmInfo.BUY_SUCCESS:
            case ShopConfirmInfo.RECHARGE_SUCCESS:
            case ShopConfirmInfo.SELL_SUCCESS:
               if(param1.code == ShopConfirmInfo.SELL_SUCCESS)
               {
                  this.addNotice(LangUtil.get("SHOP_QUICK_SALE"));
               }
         }
      }
      
      private function onRemitToWalk(param1:Event) : void
      {
         CharacterHandler.getInstance().exeMovePlayerToMap(false);
         API.guajiHandler.isStart = false;
      }
      
      private function Card_gain(param1:GuwanshoujiWindowEvent) : void
      {
         Client.getInstance().requestCard_gain(param1.level,param1.node);
      }
      
      private function onPrizeWindowQueryonlineGift(param1:PrizeWindowEvent) : void
      {
         Client.getInstance().requestQueryMonthlyGift();
      }
      
      private function openShuangxiuWindow(param1:ShuangxiuWindowEvent) : void
      {
         Client.getInstance().requestCharSearchInMap(4,null);
      }
      
      public function addSystemMsg(param1:String) : void
      {
      }
      
      private function onTroopWindowCreateTroop(param1:*) : void
      {
         if(this.enoughTroop())
         {
            Client.getInstance().requestCreateParty();
         }
      }
      
      private function onReceiveMsgs(param1:*) : void
      {
      }
      
      private function onComeinCopyBailian(param1:CopyWindowEvent) : void
      {
         if(KuaFuManager.getInstance().isJingJiApply)
         {
            KuaFuManager.getInstance().sureToCancelJingJiApply(this.sureToComeinCopyBailian,param1.level);
         }
         else
         {
            Client.getInstance().requestPveEnter(param1.level);
         }
      }
      
      public function updateInventorySlot(param1:int, param2:int, param3:int) : void
      {
         if(this.content.itemFrame.parent)
         {
            this.content.itemFrame.updateSlotData(param2,param3);
         }
      }
      
      public function useItem(param1:*, param2:Boolean = false) : void
      {
         var _loc6_:CharacterStats = null;
         var _loc7_:Boolean = false;
         var _loc8_:Boolean = false;
         if(ItemType.isItemXiaoHaoHp(param1.itemId))
         {
            if(PvpManager.getInstance().isPking)
            {
               return;
            }
            if(JueDouManager.getInstance().isJueDonIng)
            {
               return;
            }
         }
         var _loc3_:Client = Client.getInstance();
         var _loc4_:* = param1;
         var _loc5_:* = DataCenter.getInstance().getItemByUniqueId(_loc4_.uniqueId);
         if(_loc5_)
         {
            _loc4_ = ItemFactory.IItem2ItemData(_loc5_);
            if(!_loc4_.isFitMe(ItemData.FIT_JOB))
            {
               this.addNotice(CN.ITEM_JOB_NO_FIT);
               return;
            }
            if(!_loc4_.isFitMe(ItemData.FIT_LEV))
            {
               this.addNotice(CN.ITEM_LEVEL_NO_FIT);
               return;
            }
            if(ItemType.isItemXiaoHao(_loc4_.id))
            {
               if(_loc4_.id == 2000014)
               {
                  Client.getInstance().requestCreatePet(2000014);
                  return;
               }
               if(SkillHandler.getInstance().isItemCooling(_loc4_.id))
               {
                  this.addSystemMsg(CN.ITEM_COOL_WARNING);
                  return;
               }
               _loc6_ = API.dataCenter.stats;
               if((_loc4_.hp > 0 || _loc4_.hpR > 0) && _loc6_.hp <= 0)
               {
                  this.addSystemMsg(LangUtil.get("DEAD_NO_USE_ITEM"));
                  return;
               }
               _loc7_ = _loc6_.hp >= _loc6_.maxHp ? true : false;
               _loc8_ = _loc6_.mp >= _loc6_.maxMp ? true : false;
               if((_loc4_.hp > 0 || _loc4_.hpR > 0) && _loc4_.mp == 0 && _loc7_)
               {
                  this.addNotice(CN.ITEM_HP);
                  return;
               }
               if(_loc4_.hp == 0 && (_loc4_.mp > 0 || _loc4_.mpR > 0) && _loc8_)
               {
                  this.addNotice(CN.ITEM_MP);
                  return;
               }
               if((_loc4_.hp > 0 || _loc4_.hpR > 0) && _loc4_.mp > 0 && _loc7_ && _loc8_)
               {
                  this.addNotice(CN.ITEM_HM);
                  return;
               }
               DataCenter.getInstance().applayConsumeItemCooltime();
            }
            if(ItemType.isItemAZhuangBei(_loc4_.id) || ItemType.isItemALingQi(_loc4_.id) || ItemType.isItemARenJu(_loc4_.id))
            {
               _loc4_.equipmentPosition = EquipmentPosition.getItemEquipPosition(_loc4_.id);
               _loc3_.requestEquipItem(_loc4_.position,_loc4_.equipmentPosition);
            }
            else if(ItemType.isItemXiaoHao(_loc4_.id) || ItemType.isItemLiBao(_loc4_.id) || ItemType.isItemTeShuWuPin(_loc4_.id))
            {
               Client.getInstance().requestUseItem(_loc4_.position,_loc4_.id,null,param2);
            }
            else
            {
               Client.getInstance().requestUseItem(_loc4_.position,_loc4_.id,null,param2);
            }
            return;
         }
      }
      
      private function onTroopWindowRefuseApply(param1:*) : void
      {
         if(!this.enoughTroop())
         {
            return;
         }
         Client.getInstance().requestDenyPartyApplication(param1.charName);
      }
      
      private function xunBao(param1:TreasureBoxWindowEvent) : void
      {
         Client.getInstance().requestBaoxiangShow();
      }
      
      public function setCharacterData(param1:Object) : void
      {
         if(this.content.charWindow)
         {
            this.content.charWindow.setData(param1);
         }
         this.content.menuPane.setBreath(param1.breath);
         if(this.content.washPointWindow)
         {
            this.content.washPointWindow.setData(param1.ap_atk,param1.ap_def,param1.ap_dex,param1.ap_phy);
         }
      }
      
      private function onDropCoin(param1:*) : void
      {
         Client.getInstance().requestDropCocoNuts(param1.coinCount);
      }
      
      private function onPrizeWindowGetActivity(param1:PrizeWindowEvent) : void
      {
         Client.getInstance().requestGainActivity(param1.giftId);
      }
      
      public function updateUIonChangeMap() : void
      {
         if(this.content.worldMap)
         {
            this.content.worldMap.setData();
         }
      }
      
      private function kaishiShuangxiu(param1:ShuangxiuWindowEvent) : void
      {
         API.healHandler.requestToDoubleHeal(param1.partnerId);
      }
      
      private function onFriendWindowAcceptAdd(param1:*) : void
      {
         Client.getInstance().Friend_requestAcceptFriend(param1.friendId);
      }
      
      private function xinshiBaobei(param1:TreasureBoxWindowEvent) : void
      {
         Client.getInstance().requestBaoxiangOpen(param1._type,param1._position);
      }
      
      public function showItemGain(param1:int) : void
      {
      }
      
      private function onPrideCodeError(param1:Event) : void
      {
         var _loc2_:URLLoader = param1.currentTarget as URLLoader;
         _loc2_.removeEventListener(Event.COMPLETE,this.onPrideCodeComplete);
         _loc2_.removeEventListener(IOErrorEvent.IO_ERROR,this.onPrideCodeError);
         _loc2_.removeEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onPrideCodeError);
         API.ui.addNotice(LangUtil.get("WANGLUO_CUOWU"));
      }
      
      private function onTroopWindowRequestNearTroops(param1:*) : void
      {
         Client.getInstance().requestQueryPartyInMap();
      }
      
      private function onPrizeWindowQueryEverydayGift(param1:PrizeWindowEvent) : void
      {
         Client.getInstance().requestQueryEverydayGift();
      }
      
      public function addScrollAnnounce(param1:String) : void
      {
         this.content.scrolledAnnouncePane.add(param1);
      }
      
      private function onCashShopBuyFormList(param1:*) : void
      {
         Client.getInstance().requestShopping(param1.shopType,param1.sn,param1.quantity);
      }
      
      public function setSkillData(param1:Object) : void
      {
         this._tempTimeId = setTimeout(this.laterToShowSkillUpgradeTip,3000,param1);
         if(this.content.skillWindow)
         {
            this.content.skillWindow.setData(param1);
         }
         if(this.content.menuPane)
         {
            this.content.menuPane.refreshCharSkill();
         }
         if(this.content.keyboardFrame)
         {
            this.content.keyboardFrame.refreshCharSkill();
         }
      }
      
      private function kaishiYaojiang(param1:SuccessWindowEvent) : void
      {
         Client.getInstance().requestFudaiStart();
      }
      
      public function onForceQuitTroop(param1:*) : void
      {
         if(!this.enoughTroop())
         {
            return;
         }
         Client.getInstance().requestExpel(param1.data as int);
      }
      
      public function showClockInfo(param1:*) : void
      {
      }
      
      private function onTroopWindowSaveManifesto(param1:*) : void
      {
         Client.getInstance().requestUpdatePartyName(param1.manifestoContent);
      }
      
      public function onTroopChangeCaptain(param1:*) : void
      {
         if(!this.enoughTroop())
         {
            return;
         }
         Client.getInstance().requestChangeLeader(param1.data as int);
      }
      
      private function onUseChengjiu(param1:EfforDesignationWindowEvent) : void
      {
         Client.getInstance().requestChengJiuUseTitle(param1.tabid,param1.startIndex);
      }
      
      private function onDragItem(param1:ItemEvent) : void
      {
         Client.getInstance().requestMoveItem(param1.proxyData.category,param1.proxyData.position,param1.position);
      }
      
      private function onTroopWindowApplyTroop(param1:*) : void
      {
         if(!this.enoughTroop())
         {
            return;
         }
         var _loc2_:DataCenter = DataCenter.getInstance();
         if(_loc2_.isInTroop(_loc2_.stats.id))
         {
            this.addNotice(LangUtil.get("UI_ZIJIYIZAIDUIWUZHONG"));
         }
         else
         {
            Client.getInstance().requestPartyMemberApplication(param1.troopId);
         }
      }
      
      private function onTroopWindowRequestNearChars(param1:*) : void
      {
         Client.getInstance().requestCharSearchInMapWithoutParty(3);
      }
      
      private function onUnEquipItem(param1:*) : void
      {
         Client.getInstance().requestUnequipItem(param1.src,param1.dst);
      }
      
      private function onTroopWindowInvite(param1:*) : void
      {
         if(!this.enoughTroop())
         {
            return;
         }
         if(KuaFuManager.getInstance().isJingJiApply)
         {
            KuaFuManager.getInstance().sureToCancelJingJiApply(this.sureToTroopWindowInvite,param1);
         }
         else
         {
            this.sureToTroopWindowInvite(param1);
         }
      }
      
      public function onChangePKMode(param1:PKEvent) : void
      {
         if(GuajiHandler.getInstance().isStart)
         {
            GuajiHandler.getInstance().isStart = false;
         }
         Client.getInstance().requestOpenPvp_changeMode(param1.pkMode);
      }
      
      private function addNoticeImmidate(param1:String, param2:String = "#ffff00") : void
      {
         this.lastTipTime = getTimer();
         this.lastTipText = param1;
         MessageTipPane.getInstance().showMessage(param1,param2);
         this.timeId = setTimeout(this.callLaterAddNotice,this.gapTime);
      }
      
      private function onShopBuyItems(param1:*) : void
      {
         Client.getInstance().requestNPCShopBuyItem(param1.id,param1.count);
      }
      
      private function onTroopWindowKick(param1:*) : void
      {
         if(!this.enoughTroop())
         {
            return;
         }
         Client.getInstance().requestExpel(param1.charId);
      }
      
      private function onTroopWindowQuit(param1:*) : void
      {
         if(!this.enoughTroop())
         {
            return;
         }
         Client.getInstance().requestLeaveParty();
      }
      
      public function showLoginReson(param1:int) : void
      {
         switch(param1)
         {
            case LoginFailureReason.LOGIN_ACCOUNT_BLOCKED:
               this.alertInfo(CN.LOGIN_ACCOUNT_BLOCKED);
               break;
            case LoginFailureReason.LOGIN_ACCOUNT_NOT_EXISTS:
               this.alertInfo(CN.LOGIN_ACCOUNT_NOT_EXISTS);
               break;
            case LoginFailureReason.LOGIN_ACCOUNT_LOGGEDIN:
               this.alertInfo(CN.LOGIN_ACCOUNT_LOGGEDIN);
               break;
            case LoginFailureReason.LOGIN_PASSWORD_WRONG:
               this.alertInfo(CN.LOGIN_PASSWORD_WRONG);
               break;
            case LoginFailureReason.LOGIN_ACCOUNT_ERROR:
               this.alertInfo(CN.LOGIN_ACCOUNT_ERROE);
               break;
            case LoginFailureReason.LOGIN_SYSTEM_FULL:
               this.alertInfo(CN.LOGIN_SYSTEM_FULL);
               break;
            case LoginFailureReason.LOGIN_PARAMETER_ERROR:
               Config.gotoErrorUrl();
         }
      }
      
      private function onSkillWindowUpgrade(param1:*) : void
      {
         var _loc2_:int = int(param1.skillId);
         this.content.removeMessageTipPane2(8);
         Client.getInstance().requestSkillLevelUp(_loc2_);
      }
      
      private function onComeinCopy(param1:CopyWindowEvent) : void
      {
         if(KuaFuManager.getInstance().isJingJiApply)
         {
            KuaFuManager.getInstance().sureToCancelJingJiApply(this.sureToComeinCopy,param1.copyId);
         }
         else
         {
            Client.getInstance().requestCopy_open(param1.copyId);
         }
      }
      
      public function creatChar(param1:int, param2:String) : void
      {
         var _loc3_:* = new CharacterCreateInfo();
         _loc3_.name = param2;
         _loc3_.job = param1;
         _loc3_.face = 0;
         _loc3_.hair = 0;
         _loc3_.shoes = 0;
         _loc3_.weapon = 0;
         _loc3_.gender = 0;
         _loc3_.clothes = 0;
         _loc3_.pants = 0;
         Client.getInstance().requestCreatChar(_loc3_);
      }
      
      private function onAddFriend(param1:*) : void
      {
         if(param1.friendName == null)
         {
            return;
         }
         if(param1.friendName != DataCenter.getInstance().stats.name)
         {
            Client.getInstance().Friend_requestAddFriend(param1.friendId);
         }
         else
         {
            this.addNotice(LangUtil.get("FAMILLY_MANAGER_BUNEG_BA_ZIJI_JIA_HAOYOU"));
         }
      }
      
      private function onWangBossWindowRequestData(param1:WangBossWindowEvent) : void
      {
         if(!this.content.wangBossWindow)
         {
            Client.getInstance().requestWangList();
         }
         else
         {
            this.content.setDOShow(UIConfig.WANG_BOSS_WINDOW,false);
         }
      }
      
      private function onShopEtcXiuli(param1:ShopWindowEvent) : void
      {
         Client.getInstance().requestRepairEquip(param1.repairType);
      }
      
      private function onTroopWindowChangeCaptain(param1:*) : void
      {
         if(!this.enoughTroop())
         {
            return;
         }
         Client.getInstance().requestChangeLeader(param1.charId);
      }
      
      private function onMinusFameHand(param1:*) : void
      {
         var _loc2_:Object = param1.data;
         Client.getInstance().requestReduceFame(int(param1.data));
      }
      
      private function onClearPackStorage(param1:StorageWindowEvent) : void
      {
         Client.getInstance().requestItemSort(1);
      }
      
      private function onCharWindowTroopInvite(param1:*) : void
      {
         Client.getInstance().requestInvite(param1.charName);
      }
      
      private function onShortcutColumnSetDefaultSkill(param1:*) : void
      {
         SkillHandler.getInstance().fireSkillKeyDown(param1.skillId);
      }
      
      private function onShopSellItems(param1:*) : void
      {
         Client.getInstance().requestNPCShopSellItem(param1.slot,param1.id,param1.count);
      }
      
      public function onTroopInvite(param1:*) : void
      {
         if(!this.enoughTroop())
         {
            return;
         }
         Client.getInstance().requestInvite(param1["data"] as String);
      }
      
      private function onCharWindowWhisper(param1:*) : void
      {
         if(param1.charName == DataCenter.getInstance().stats.name)
         {
            this.content.chatPane.addSysMsg(CN.CHAT_NOT_SELF,MessagePosition.WHISPER);
            return;
         }
         Client.getInstance().requestWhisperFindPlayer(param1.charName);
      }
      
      public function setMiniMapMap(param1:Object) : void
      {
         this.content.smallMapWindow.setMap(param1);
      }
      
      private function onDropItem(param1:*) : void
      {
         Client.getInstance().requestDropItem(param1["category"],param1["src"],param1["dropCount"]);
      }
      
      public function setTradeGold(param1:TradeWindowEvent) : void
      {
         Client.getInstance().requestSetTradeCocoNuts(param1.coinTrade);
      }
      
      public function setTradePet(param1:TradeWindowEvent) : void
      {
         if(param1.myType == TradeWindowEvent.JIAOYI_TYPE)
         {
            Client.getInstance().requestSetTradePet(param1.id,1);
         }
      }
      
      private function onPrizeWindowGetOnlineGift(param1:PrizeWindowEvent) : void
      {
         Client.getInstance().requestGainMonthlyGift();
      }
      
      private function onCashShopExtendBag(param1:*) : void
      {
         Client.getInstance().requestCategoryExtend();
      }
      
      private function onPrizeWindowGetViewGift(param1:PrizeWindowEvent) : void
      {
         Client.getInstance().requestGainFirstLoginGift(param1.giftId);
      }
      
      public function clearForgeWindow() : void
      {
      }
      
      private function callLaterAddNotice() : void
      {
         clearTimeout(this.timeId);
         if(this.tips.length > 0)
         {
            this.addNoticeImmidate(this.tips.shift(),this.colors.shift());
         }
      }
      
      private function onPrideCodeComplete(param1:Event) : void
      {
         var _loc2_:URLLoader = param1.currentTarget as URLLoader;
         _loc2_.removeEventListener(Event.COMPLETE,this.onPrideCodeComplete);
         _loc2_.removeEventListener(IOErrorEvent.IO_ERROR,this.onPrideCodeError);
         _loc2_.removeEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onPrideCodeError);
         var _loc3_:String = _loc2_.data as String;
         var _loc4_:int = int(parseInt(_loc3_));
         switch(_loc4_)
         {
            case 1:
               this.addNotice(LangUtil.get("PRIZE_CODE_RET1"));
               this.content.setDOShow(UIConfig.PRIZE_WINDOW_F,true);
               if(this.content.prizeWindow)
               {
                  this.content.prizeWindow.changeUpdateHuodongTab();
               }
               break;
            case -107:
               this.addNotice(LangUtil.get("PRIZE_CODE_RET2"));
               break;
            case -108:
               this.addNotice(LangUtil.get("PRIZE_CODE_RET3"));
               break;
            case -108:
               this.addNotice(LangUtil.get("PRIZE_CODE_RET4"));
               break;
            case -112:
            case -113:
               this.addNotice(LangUtil.get("PRIZE_CODE_RET5"));
               break;
            case -106:
               this.addNotice(LangUtil.get("PRIZE_CODE_RET6"));
               break;
            default:
               this.addNotice(LangUtil.get("PRIZE_CODE_RET6"));
         }
      }
      
      private function xiulianXinfa(param1:XinfaWindowEvent) : void
      {
         Client.getInstance().requestXinfaChange(param1.skillId);
      }
      
      private function laterToShowSkillUpgradeTip(param1:Object) : void
      {
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         clearTimeout(this._tempTimeId);
         var _loc2_:Array = [param1.groups1,param1.groups2,param1.groups3];
         var _loc3_:int = int(_loc2_.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = _loc2_[_loc4_] ? int(_loc2_[_loc4_].length) : 0;
            _loc7_ = 0;
            while(_loc7_ < _loc5_)
            {
               _loc6_ = _loc2_[_loc4_][_loc7_];
               if(_loc6_ && !_loc6_.isStudied && Boolean(_loc6_.isCanStudy))
               {
                  this.content.removeSkillRightTips(MessageTipPane2.TYPE_NEW_SKILL,_loc6_.studyReqSkillId);
                  this.content.showMessageTipPane2(MessageTipPane2.TYPE_NEW_SKILL,_loc6_.studyReqSkillId);
               }
               if(Boolean(_loc6_) && Boolean(API.dataCenter.isSkillCanUpgrade(_loc6_)))
               {
                  this.content.showMessageTipPane2(MessageTipPane2.TYPE_SKILL_LEVEL_UP,_loc6_.id);
               }
               _loc7_++;
            }
            _loc4_++;
         }
      }
      
      private function onGuajiStop(param1:GuaJiEvent) : void
      {
         GuajiHandler.getInstance().isStart = false;
      }
      
      public function setLingQiItemsData(param1:Array) : void
      {
         if(this.content.charWindow)
         {
            this.content.charWindow.setEquipLingQiData(param1);
         }
      }
      
      public function setRenJuItemsData(param1:Array) : void
      {
         if(this.content.charWindow)
         {
            this.content.charWindow.setEquipRenJuData(param1);
         }
      }
      
      private function onPrizeRequestQueryActivity(param1:PrizeWindowEvent) : void
      {
         Client.getInstance().requestQueryActivity(0);
      }
      
      private function onFudai(param1:ItemEvent) : void
      {
         Client.getInstance().requestFudaiOpen(param1.position);
      }
      
      private function onRemoveFriend(param1:*) : void
      {
         Client.getInstance().Friend_requestDeleteFriend(param1.friendId);
      }
      
      private function onPlyMoney(param1:StorageWindowEvent) : void
      {
         Client.getInstance().requestStorageTakeMoney(param1.money);
      }
      
      public function sureToComeinCopyBailian(param1:int) : void
      {
         Client.getInstance().requestPveEnter(param1);
      }
      
      private function enoughTroop() : Boolean
      {
         if(MuYeDaZhanManager.getInstance().isInMuYeDaZhan)
         {
            this.addNotice(LangUtil.get("MUYEDAZHAN_TROOP_PROMPT"));
            return false;
         }
         if(JueDouManager.getInstance().isJueDonIng)
         {
            this.addNotice(LangUtil.get("JUEDOU_MATCH_INT"));
            return false;
         }
         return true;
      }
      
      private function onDelBlack(param1:*) : void
      {
         Client.getInstance().Friend_requestUnbanFriend(param1.friendId);
      }
      
      private function onSendChatText(param1:ChatEvent) : void
      {
         var _loc2_:Int32List = null;
         var _loc3_:Int32List = null;
         var _loc4_:DataCenter = null;
         var _loc5_:Array = null;
         var _loc6_:Boolean = false;
         var _loc7_:* = undefined;
         var _loc8_:int = 0;
         switch(param1.chatType)
         {
            case ChatType.WHISPER:
               Client.getInstance().requestWhisperTalk(param1.playName,param1.chatText,param1.tag);
               break;
            case ChatType.PUBLIC_CHAT:
               Client.getInstance().requestWorldChat(param1.chatText,param1.tag);
               break;
            case ChatType.PUTONG:
               switch(param1.chatText)
               {
                  case "debug ai":
                     Config.DEBUG_AI = !Config.DEBUG_AI;
                     break;
                  case "debug skill":
                     Config.DEBUG_SKILL = !Config.DEBUG_SKILL;
                     break;
                  case "debug mob skill":
                     Config.DEBUG_MOB_SKILL = !Config.DEBUG_MOB_SKILL;
                     break;
                  case "debug path":
                     Config.DEBUG_MONSTER_PATH = !Config.DEBUG_MONSTER_PATH;
                     break;
                  case "debug gj":
                     Config.DEBUG_GUAJI = !Config.DEBUG_GUAJI;
                     break;
                  case "debug birth":
                     Config.DEBUG_MONSTER_BIRTH = !Config.DEBUG_MONSTER_BIRTH;
                     break;
                  case "debug clear":
                     _loc7_ = API.map.effectsLayer.graphics;
                     _loc7_.clear();
               }
               Client.getInstance().requestGeneralChat(param1.chatText,param1.tag);
               break;
            case ChatType.GROUP:
               _loc2_ = BuddyFactory.getGroupMemberIds(param1.groupName);
               Client.getInstance().requestMultiChatForBuddy(_loc2_,param1.chatText,param1.tag);
               break;
            case ChatType.DUIWU:
               _loc3_ = new Int32List();
               _loc4_ = DataCenter.getInstance();
               this.content.chatPane.addTroopChatText(param1.chatText,"",true);
               _loc5_ = _loc4_.partyStatus ? _loc4_.partyStatus.getPlayerIdOnline() : null;
               if(_loc5_)
               {
                  _loc8_ = 0;
                  while(_loc8_ < _loc5_.length)
                  {
                     _loc3_.push(_loc5_[_loc8_]);
                     _loc8_++;
                  }
                  Client.getInstance().requestMultiChatForParty(param1.chatText,param1.tag);
                  break;
               }
               this.content.chatPane.addSysMsg(LangUtil.get("UI_WEIJIARU_ZUDUI_HUO_MEIYOU_DUIYUAN"),MessagePosition.PARTY);
               break;
            case ChatType.BANGPAI:
               _loc6_ = this.content.famillyManager.hasFamilly;
               if(_loc6_)
               {
                  Client.getInstance().requestMultiChatForGuild(param1.chatText,param1.tag);
                  break;
               }
               this.content.chatPane.addSysMsg(LangUtil.get("UI_WEIJIARU_JIAZU"),MessagePosition.GUILD);
               break;
            case ChatType.SPEAKER:
               Client.getInstance().requestLabaMessage(DataCenter.getInstance().stats.name,param1.chatText,param1.tag);
         }
      }
      
      public function openNpcShop(param1:*) : void
      {
         var _loc3_:ShopItemList = null;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:ItemData = null;
         var _loc7_:Object = null;
         var _loc2_:Object = new Object();
         _loc2_.npcId = param1.npcId;
         _loc2_.groups = [];
         _loc2_.canRechargeItems = [];
         for each(_loc3_ in param1.tabs)
         {
            _loc4_ = new Object();
            _loc2_.groups.push(_loc4_);
            _loc4_.name = _loc3_.name;
            _loc4_.items = [];
            for each(_loc5_ in _loc3_)
            {
               _loc6_ = ItemFactory.createSingleItem(_loc5_.itemId);
               _loc6_.price = _loc5_.price;
               _loc6_.maxCount = _loc5_.buyCount;
               _loc6_.count = 1;
               _loc4_.items.push(_loc6_);
               if(_loc5_.canRecharge)
               {
                  _loc7_ = new Object();
                  _loc7_.id = _loc5_.itemId;
                  _loc7_.slotMax = _loc5_.slotMax;
                  _loc2_.canRechargeItems.push(_loc7_);
               }
            }
         }
         this.content.showShopWindow();
         if(this.content.shopWindow)
         {
            this.content.shopWindow.setData(_loc2_);
         }
         WaiGuaHandler.getInstance().autoBuyItemFromSD();
      }
      
      public function sureToComeinCopy(param1:int) : void
      {
         Client.getInstance().requestCopy_open(param1);
      }
      
      private function lingQuBaobei(param1:TreasureBoxWindowEvent) : void
      {
         Client.getInstance().requestBaoxiangGain();
      }
      
      private function signIn(param1:CharactorEvent) : void
      {
         Client.getInstance().requestGainEverydayGift();
      }
      
      private function onChangeShortcut(param1:*) : void
      {
         this.content.menuPane.setShortcutKeyData(param1.data);
         var _loc2_:Dictionary = DataCenter.getInstance().keyMap;
         DataCenter.getInstance().keyMap = ShortCutFacotry.createNewKeyMap(_loc2_,param1.data);
         this.content.menuPane.setToolTip(DataCenter.getInstance().keyMap);
         CharacterConfig.getInstance().updateKeyData(DataCenter.getInstance().keyMap);
         CharacterConfig.getInstance().synch();
         if(API.player)
         {
            API.player.initCombo();
         }
      }
      
      public function requestUninlay(param1:int, param2:int) : void
      {
         Client.getInstance().requestUninlay(param1,param2);
      }
      
      public function showBossInfo(param1:*) : void
      {
      }
      
      private function onStoreItemActive(param1:StorageWindowEvent) : void
      {
         Client.getInstance().requestStorageExtend();
      }
      
      public function onShowPortalPanel(param1:int, param2:String) : void
      {
         if(this.tempSaveConfirmPortalId == int.MIN_VALUE)
         {
            API.gameKey.setKeyControl(1,0);
            this.tempSaveConfirmPortalId = param1;
            this.tempSaveConfirmPortalDialog = API.ui.showMessageDialog(param2,API.stage,this.__confirmShowPortal,true,1 | 2);
            this.tempSaveConfirmPortalTimeoutId = setTimeout(this.onPortalPanelTimeout,60000,param1);
         }
      }
      
      private function onPortalPanelTimeout(param1:int) : void
      {
         if(this.tempSaveConfirmPortalId != param1 || !this.tempSaveConfirmPortalDialog)
         {
            return;
         }
         var _loc2_:MDialog = this.tempSaveConfirmPortalDialog;
         this.sendPortalPanelConfirm(false);
         _loc2_.destroy();
         this.tempSaveConfirmPortalDialog = null;
         this.tempSaveConfirmPortalId = int.MIN_VALUE;
      }
      
      private function onOpenCopy(param1:CopyWindowEvent) : void
      {
         Client.getInstance().requestCopy_getHistory();
      }
      
      public function updataTroopStatus(param1:PartyStatus) : void
      {
         var _loc2_:Object = null;
         var _loc5_:PartyCharacter = null;
         var _loc3_:DataCenter = DataCenter.getInstance();
         _loc3_.partyStatus = param1;
         var _loc4_:Array = [];
         for each(_loc5_ in param1.partyCharacters)
         {
            if(_loc5_.partyCharId > 0)
            {
               _loc4_.push({
                  "id":_loc5_.partyCharId,
                  "name":_loc5_.partyCharName,
                  "face":_loc5_.face,
                  "gender":1,
                  "level":_loc5_.level,
                  "jobId":_loc5_.jobId,
                  "family":_loc5_.familly,
                  "mapId":_loc5_.mapId,
                  "isCaptain":_loc5_.partyCharId == param1.leaderId,
                  "isOnline":_loc5_.channelIndex != -2,
                  "isInSameMap":_loc3_.stats.id == _loc5_.partyCharId || _loc5_.mapId == _loc3_.stats.mapId && _loc5_.channelIndex + 1 == _loc3_.channelId
               });
            }
         }
         _loc2_ = {
            "members":_loc4_,
            "manifesto":param1.partyName
         };
         if(this.content.troopWindow)
         {
            this.content.troopWindow.setTroopData(_loc2_);
         }
         if(!SysCfg.getInstance().hideTroopInfoPane)
         {
            if(_loc2_.members.length > 1)
            {
               if(!this.content.troopHPPane)
               {
                  this.content.setDOShow(UIConfig.TROOP_HP_PANE_F,true);
               }
               this.content.troopHPPane.setData(_loc2_.members);
               if(!this.content.troopHPPane.parent)
               {
                  this.content.setDOShow2(this.content.troopHPPane,true);
               }
            }
            else if(this.content.troopHPPane)
            {
               this.content.troopHPPane.removeData();
            }
         }
         var _loc6_:* = this.content.windowMap[UIConfig.KUAFU_JINGJI_INFO_WINDOW];
         if(_loc6_)
         {
            this.content.setDOShow(UIConfig.KUAFU_JINGJI_INFO_WINDOW,true);
         }
      }
      
      public function showCopyInfo() : void
      {
      }
      
      public function setHunjieItemsData(param1:Array) : void
      {
         if(this.content.charWindow)
         {
            this.content.charWindow.setEquipHunjieData(param1);
         }
      }
      
      private function onUnidentify(param1:ItemEvent) : void
      {
      }
      
      public function requestChangeAptitude(param1:int, param2:int) : void
      {
         Client.getInstance().requestChangeAptitude(param1,param2);
      }
      
      private function onStoreItemMove(param1:StorageWindowEvent) : void
      {
         Client.getInstance().requestStorageMove(param1.src,param1.dst);
      }
      
      private function onOriginRelive(param1:ReliveEvent) : void
      {
         Client.getInstance().requestReviveInplace(param1.itemId);
      }
      
      private function onTropInviteAccept(param1:*) : void
      {
         if(!this.enoughTroop())
         {
            return;
         }
         Client.getInstance().requestAcceptInvitation(param1.troopId);
      }
      
      public function requestStrength(param1:int, param2:int) : void
      {
         Client.getInstance().requestStrength(param1,param2);
      }
      
      public function onTradeWindowRefuseInvite(param1:TradeWindowEvent) : void
      {
         Client.getInstance().requestDeclineTradeInvitation(param1.id);
      }
      
      private function onShopRechargeItems(param1:*) : void
      {
         Client.getInstance().requestNPCShopRechargeItem(param1.src);
      }
      
      public function onTradeWindowAcceptInvite(param1:TradeWindowEvent) : void
      {
         Client.getInstance().requestAcceptTradeInvitation(param1.id);
      }
      
      public function openPathFindWindow(param1:Object) : void
      {
         this.content.setRemitMapWindowVisible(param1);
      }
      
      public function addNoticePlayInfo(param1:String, param2:String = "#ff0000") : void
      {
         API.stage.addChild(NoticePlayInfoWindow.getInstance());
         NoticePlayInfoWindow.getInstance().addNotice(param1,param2);
      }
      
      private function onQuestItemHandWindowHand(param1:QuestItemHandWindowEvent) : void
      {
         Client.getInstance().requestNPCMoreTalkEx(NPCTalkCmdType.COMMIT,param1.value);
      }
      
      public function setEquipedItemsData(param1:Array) : void
      {
         if(this.content.charWindow)
         {
            this.content.charWindow.setEquipData(param1);
         }
      }
      
      private function onClearDropStorage(param1:StorageWindowEvent) : void
      {
         Client.getInstance().requestStorateRemoveItem(param1.src);
      }
   }
}

